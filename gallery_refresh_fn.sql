-- ============================================================
-- GALERI KORREM: download album Google Photos langsung di DB
-- Jalankan SEKALI di Supabase Dashboard -> SQL Editor
-- Setelah ini, tombol "Simpan" di panel admin galeri akan:
--   unduh album (di sisi database) -> simpan daftar URL ke foto_json
--   -> galeri tampil dari DB tanpa proxy.
-- ============================================================

create extension if not exists pg_net;

create or replace function public.refresh_gallery_album(p_url text)
returns text
language plpgsql
security definer
set search_path = public, net
as $$
declare
  v_req bigint;
  v_resp jsonb;
  v_status int;
  v_content text;
  v_url text := p_url;
  v_urls jsonb;
  v_try int;
begin
  -- ikuti redirect maksimal 3x (photos.app.goo.gl -> photos.google.com/share/...)
  for hop in 1..3 loop
    v_req := net.http_get(v_url);
    v_try := 0;
    v_resp := null;
    loop
      v_try := v_try + 1;
      exit when v_try > 60;              -- tunggu maksimal ~15 detik
      perform pg_sleep(0.25);
      select response into v_resp from net._http_response where id = v_req;
      exit when v_resp is not null;
    end loop;

    if v_resp is null then
      return 'ERROR: TIMEOUT';
    end if;

    v_status := (v_resp->>'status_code')::int;
    exit when v_status between 200 and 299;

    if v_status between 300 and 399 then
      v_url := v_resp->'headers'->>'location';
      if v_url is null then
        return 'ERROR: REDIRECT TANPA LOCATION';
      end if;
      continue;
    end if;

    return 'ERROR: HTTP ' || v_status;
  end loop;

  if v_resp is null then
    return 'ERROR: TIMEOUT';
  end if;

  v_content := v_resp->>'content';
  if v_content is null or length(v_content) = 0 then
    return 'ERROR: KOSONG';
  end if;

  -- ekstrak URL langsung semua foto di album
  select coalesce(json_agg(distinct t.x), '[]'::jsonb) into v_urls
  from (
    select (regexp_matches(v_content, 'https://lh3\.googleusercontent\.com/pw/[A-Za-z0-9_-]+', 'g'))[1] as x
  ) t;

  if json_array_length(v_urls) = 0 then
    return 'ERROR: TIDAK ADA FOTO (pastikan album di-share publik via link)';
  end if;

  update masjid_schedules
  set foto_json = v_urls::text,
      link_foto = p_url
  where nama_masjid = '__galeri_album__';

  if not found then
    insert into masjid_schedules (nama_masjid, alamat_masjid, link_foto, foto_json, jadwal_dibersihkan, aksi_ke, status_selesai, nama_takmir, no_wa_takmir)
    values ('__galeri_album__', 'Baris internal galeri - jangan dihapus', p_url, v_urls::text, '1970-01-01', 0, false, '', '');
  end if;

  return 'OK: ' || v_urls::text;
end;
$$;

-- hanya admin yang login boleh memanggil (dari panel galeri)
revoke execute on function public.refresh_gallery_album(text) from anon, public;
grant execute on function public.refresh_gallery_album(text) to authenticated;
