-- Samakan kategori pengeluaran dengan desain Figma Manual Logging.
-- Slug lama dipertahankan karena dipakai seed.sql dan tes database.

update public.kategori
set name = 'Makanan & Minuman', color_hex = '#B82BFF'
where slug = 'makanan';

update public.kategori
set color_hex = '#B82BFF'
where slug = 'transportasi';

update public.kategori
set name = 'Tagihan & Utilitas', icon_name = 'lightbulb', color_hex = '#FFA42B'
where slug = 'tagihan';

insert into public.kategori (name, slug, group_name, icon_name, color_hex) values
  ('Kebutuhan Rumah Tangga', 'kebutuhan-rumah-tangga', 'expense', 'shopping_basket', '#FFA42B'),
  ('Hewan Peliharaan', 'hewan-peliharaan', 'expense', 'pets', '#FFA42B'),
  ('Keluarga', 'keluarga', 'expense', 'family', '#FFA42B')
on conflict (slug) do update
set name = excluded.name,
    icon_name = excluded.icon_name,
    color_hex = excluded.color_hex,
    is_active = true;

-- Dinonaktifkan, bukan dihapus: transaksi dan budget lama tetap merujuk ke sini.
update public.kategori
set is_active = false
where slug in ('belanja', 'hiburan', 'kesehatan');
