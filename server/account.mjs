import { ApiError } from './ai.mjs';

const uuidPattern = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const months = 6;
const transactionLimit = 1000;
const recentLimit = 40;

function jakartaToday(now) {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Jakarta', year: 'numeric', month: '2-digit', day: '2-digit',
  }).format(now);
}

function monthKeys(today) {
  const [year, month] = today.split('-').map(Number);
  return Array.from({ length: months }, (_, index) => {
    const date = new Date(Date.UTC(year, month - 1 - (months - 1 - index), 1));
    return date.toISOString().slice(0, 7);
  });
}

const rupiah = value => Math.round(Number(value) || 0);

/**
 * Builds a compact summary from rows that already belong to one account.
 * Rows whose user_id differs from the verified account are dropped.
 */
export function summarizeAccount({ userId, today, transactions, budgets, truncated = false }) {
  const keys = monthKeys(today);
  const currentMonth = keys.at(-1);
  const own = transactions.filter(row => row.user_id === userId);
  const monthly = new Map(keys.map(key => [key, { bulan: key, pemasukan: 0, pengeluaran: 0 }]));
  const categories = new Map();

  for (const row of own) {
    const amount = rupiah(row.amount);
    const month = monthly.get(String(row.transaction_date).slice(0, 7));
    if (!month) continue;
    if (row.type === 'income') month.pemasukan += amount;
    if (row.type === 'expense') {
      month.pengeluaran += amount;
      if (month.bulan === currentMonth) {
        const name = row.kategori?.name ?? 'Tanpa kategori';
        categories.set(name, (categories.get(name) ?? 0) + amount);
      }
    }
  }

  return {
    tanggalHariIni: today,
    periodeData: { mulai: `${keys[0]}-01`, sampai: today },
    ringkasanBulanan: [...monthly.values()].map(month => ({
      ...month, selisih: month.pemasukan - month.pengeluaran,
    })),
    pengeluaranPerKategoriBulanIni: [...categories]
      .map(([kategori, total]) => ({ kategori, total }))
      .sort((a, b) => b.total - a.total),
    budgetAktif: budgets.filter(row => row.user_id === userId).map(row => {
      const batas = rupiah(row.limit_amount);
      const terpakai = rupiah(row.total_terpakai);
      return {
        kategori: row.kategori?.name ?? 'Tanpa kategori',
        periode: row.period_type,
        mulai: row.start_date,
        selesai: row.end_date,
        batas,
        terpakai,
        sisa: batas - terpakai,
        persenTerpakai: batas > 0 ? Math.round((terpakai / batas) * 100) : 0,
      };
    }),
    transaksiTerbaru: own.slice(0, recentLimit).map(row => ({
      tanggal: row.transaction_date,
      jenis: row.type === 'income' ? 'pemasukan' : 'pengeluaran',
      kategori: row.kategori?.name ?? 'Tanpa kategori',
      nominal: rupiah(row.amount),
      keterangan: typeof row.description === 'string' ? row.description.slice(0, 120) : '',
    })),
    jumlahTransaksiDibaca: own.length,
    dataTerpotong: truncated,
  };
}

/**
 * Loads the signed-in user's own transactions and budgets.
 *
 * The caller's Supabase access token is verified with Supabase Auth, and every
 * database read is sent with that same token, so Row Level Security applies.
 * The user_id filter comes from the verified session, never from the request.
 * Returns null when the request has no session (demo or signed-out chat).
 */
export function createAccountContextLoader({
  url, publishableKey, fetchImpl = fetch, now = () => new Date(),
}) {
  async function call(path, authorization) {
    let response;
    try {
      response = await fetchImpl(new URL(path, url), {
        headers: { apikey: publishableKey, Authorization: authorization },
        signal: AbortSignal.timeout(8000),
      });
    } catch {
      throw new ApiError(502, 'Data akun tidak dapat dibaca. Coba lagi.');
    }
    if ([401, 403].includes(response.status)) {
      throw new ApiError(401, 'Sesi berakhir. Masuk lagi untuk memakai AI Chat dengan data akunmu.');
    }
    if (!response.ok) throw new ApiError(502, 'Data akun tidak dapat dibaca. Coba lagi.');
    try { return await response.json(); }
    catch { throw new ApiError(502, 'Data akun tidak dapat dibaca. Coba lagi.'); }
  }

  return async function loadAccountContext(authorization) {
    if (authorization == null || authorization === '') return null;
    if (typeof authorization !== 'string' || !/^Bearer [\w.-]+$/.test(authorization)) {
      throw new ApiError(401, 'Sesi tidak valid. Masuk lagi untuk memakai AI Chat.');
    }
    if (!url || !publishableKey) {
      throw new ApiError(503, 'Konfigurasi Supabase belum tersedia di server.');
    }

    const user = await call('/auth/v1/user', authorization);
    const userId = user?.id;
    if (typeof userId !== 'string' || !uuidPattern.test(userId)) {
      throw new ApiError(401, 'Sesi tidak valid. Masuk lagi untuk memakai AI Chat.');
    }

    const today = jakartaToday(now());
    const start = `${monthKeys(today)[0]}-01`;
    const owner = `user_id=eq.${userId}`;
    const [transactions, budgets] = await Promise.all([
      call('/rest/v1/transaksi?select=user_id,type,amount,transaction_date,description,kategori(name)'
        + `&${owner}&transaction_date=gte.${start}&transaction_date=lte.${today}`
        + `&order=transaction_date.desc,id.desc&limit=${transactionLimit}`, authorization),
      call('/rest/v1/budget?select=user_id,limit_amount,period_type,start_date,end_date,'
        + `total_terpakai,kategori(name)&${owner}&start_date=lte.${today}&end_date=gte.${today}`
        + '&order=start_date.desc&limit=100', authorization),
    ]);
    if (!Array.isArray(transactions) || !Array.isArray(budgets)) {
      throw new ApiError(502, 'Data akun tidak dapat dibaca. Coba lagi.');
    }
    return summarizeAccount({
      userId, today, transactions, budgets,
      truncated: transactions.length >= transactionLimit,
    });
  };
}
