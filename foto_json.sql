-- Jalankan SEKALI di Supabase Dashboard -> SQL Editor
-- Kolom foto_json menyimpan daftar URL langsung foto album (dipakai galeri, tanpa proxy)
alter table masjid_schedules add column if not exists foto_json text;

update masjid_schedules
set foto_json = '["https://lh3.googleusercontent.com/pw/AP1GczMdeXYkIuHsUak_VRSj1nGyqD1mLCYZZoJtsG6CdLKDXQtu-GDHPHJP1uJaQONbgqZJCdc0TKwKVsnLvbMcKucXeUh4neo_GQ2GE0TKVsnBeJkb3g", "https://lh3.googleusercontent.com/pw/AP1GczMZRvCgR3QQEwLgAFgMsFuNlH38iz0yIfBK6FKV1c0apVw5OXLlNtjduaKEYEA-zWbqzqoqjwZryRR7j6S1mTAHfnhL33oznouCu3H3oetraUZ-0w", "https://lh3.googleusercontent.com/pw/AP1GczNGX4ntMgn3cg0D8grdn3ygTlLCmSdO0P8uf3YtHw4daJ9KARA0oycS8Egy5UPS335e5CuUygP214fIKwGu3d1D1s50KXfZfxCXZcRJyhMy35Lbxg", "https://lh3.googleusercontent.com/pw/AP1GczNak88JjUvxQCgbKnv-fJXfOnfBb_Qc0dnnfIVE6h9VZEVWrTZmSOPUDTJMZxThYoRLacaxBI5-vceMEYj-MT5mKRXOb8lNjYwASigUPwaA03ok3w"]'
where nama_masjid = '__galeri_album__';
