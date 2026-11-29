import assert from 'node:assert/strict';
import { once } from 'node:events';
import test from 'node:test';

import { createAccountContextLoader, summarizeAccount } from './account.mjs';
import { ApiError } from './ai.mjs';
import { createApp } from './index.mjs';

const me = '11111111-1111-4111-8111-111111111111';
const other = '22222222-2222-4222-8222-222222222222';
const now = () => new Date('2026-11-29T05:00:00Z');

function fakeSupabase({ user = { id: me }, transactions = [], budgets = [], status = {} } = {}) {
  const requests = [];
  const fetchImpl = async (url, options) => {
    const target = new URL(url);
    requests.push({ url: target, headers: options.headers });
    const route = target.pathname;
    if (status[route]) return new Response('{}', { status: status[route] });
    if (route === '/auth/v1/user') return Response.json(user);
    if (route === '/rest/v1/transaksi') return Response.json(transactions);
    if (route === '/rest/v1/budget') return Response.json(budgets);
    return new Response('{}', { status: 404 });
  };
  const load = createAccountContextLoader({
    url: 'https://project.supabase.co', publishableKey: 'sb_publishable_test', fetchImpl, now,
  });
  return { load, requests };
}

test('no session means no account data and no database call', async () => {
  const { load, requests } = fakeSupabase();
  assert.equal(await load(undefined), null);
  assert.equal(requests.length, 0);
});

test('malformed or rejected sessions are refused', async () => {
  const { load } = fakeSupabase();
  await assert.rejects(load('Token abc'), e => e instanceof ApiError && e.status === 401);
  const expired = fakeSupabase({ status: { '/auth/v1/user': 401 } });
  await assert.rejects(expired.load('Bearer expired'), e => e.status === 401);
  assert.equal(expired.requests.length, 1);
});

test('reads only with the caller token and the verified user id', async () => {
  const { load, requests } = fakeSupabase();
  await load('Bearer user-token');
  assert.equal(requests.length, 3);
  for (const request of requests) {
    assert.equal(request.headers.Authorization, 'Bearer user-token');
    assert.equal(request.headers.apikey, 'sb_publishable_test');
  }
  const reads = requests.filter(request => request.url.pathname.startsWith('/rest/v1/'));
  assert.deepEqual(reads.map(request => request.url.searchParams.get('user_id')),
    [`eq.${me}`, `eq.${me}`]);
  assert.equal(reads[0].url.searchParams.getAll('transaction_date')[0], 'gte.2026-06-01');
});

test('rows that belong to another account never reach the summary', async () => {
  const { load } = fakeSupabase({
    transactions: [
      { user_id: me, type: 'expense', amount: 25000, transaction_date: '2026-11-28',
        description: 'Makan siang', kategori: { name: 'Makanan' } },
      { user_id: other, type: 'expense', amount: 999000, transaction_date: '2026-11-28',
        description: 'Rahasia orang lain', kategori: { name: 'Belanja' } },
    ],
    budgets: [
      { user_id: other, limit_amount: 1, total_terpakai: 0, kategori: { name: 'Belanja' } },
    ],
  });
  const summary = await load('Bearer user-token');
  const text = JSON.stringify(summary);
  assert.doesNotMatch(text, /Rahasia orang lain|999000|user_id/);
  assert.equal(summary.budgetAktif.length, 0);
  assert.equal(summary.transaksiTerbaru.length, 1);
});

test('summary totals months, categories, and budgets', () => {
  const summary = summarizeAccount({
    userId: me,
    today: '2026-11-29',
    transactions: [
      { user_id: me, type: 'income', amount: '5000000.00', transaction_date: '2026-11-01' },
      { user_id: me, type: 'expense', amount: 50000, transaction_date: '2026-11-10',
        kategori: { name: 'Makanan' } },
      { user_id: me, type: 'expense', amount: 20000, transaction_date: '2026-11-11',
        kategori: { name: 'Makanan' } },
      { user_id: me, type: 'expense', amount: 100000, transaction_date: '2026-10-05',
        kategori: { name: 'Transportasi' } },
    ],
    budgets: [{ user_id: me, limit_amount: 500000, total_terpakai: 70000, period_type: 'monthly',
      start_date: '2026-11-01', end_date: '2026-11-30', kategori: { name: 'Makanan' } }],
  });
  assert.deepEqual(summary.ringkasanBulanan.map(month => month.bulan),
    ['2026-06', '2026-07', '2026-08', '2026-09', '2026-10', '2026-11']);
  assert.deepEqual(summary.ringkasanBulanan.at(-1),
    { bulan: '2026-11', pemasukan: 5000000, pengeluaran: 70000, selisih: 4930000 });
  assert.deepEqual(summary.pengeluaranPerKategoriBulanIni, [{ kategori: 'Makanan', total: 70000 }]);
  assert.equal(summary.budgetAktif[0].sisa, 430000);
  assert.equal(summary.budgetAktif[0].persenTerpakai, 14);
});

test('chat endpoint forwards the caller token to the account loader', async t => {
  const seen = [];
  const server = createApp({
    answer: async (_body, loadAccount) => ({ reply: JSON.stringify(await loadAccount()) }),
    loadAccount: async authorization => { seen.push(authorization); return { ok: true }; },
  });
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  t.after(() => server.close());
  const response = await fetch(`http://127.0.0.1:${server.address().port}/api/chat`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: 'Bearer user-token' },
    body: JSON.stringify({ message: 'Berapa pengeluaran saya?' }),
  });
  assert.equal(response.status, 200);
  assert.deepEqual(seen, ['Bearer user-token']);
});
