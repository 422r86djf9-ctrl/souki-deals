begin;
-- SOUKI DEALS : mise a jour 025 (video du commerce, 10 secondes). Relancable.
-- 025 : vidéo du commerce (10 secondes). Le commerçant filme ses produits depuis « Mes produits » ;
-- le client voit le clip, sans le son et en boucle, en haut de la fiche du commerce.
-- Vidéos dans le stockage public « clips » : shops/<commerce>/<fichier>.mp4 (ou .mov)
-- Les clients peuvent signaler la vidéo ; le fondateur peut la retirer. Relançable.

alter table public.shops add column if not exists clip_path text;
alter table public.shops add column if not exists clip_updated_at timestamptz;

-- La vidéo doit être rangée dans le dossier du commerce
create or replace function public.guard_shop_clip()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.clip_path is not null and new.clip_path !~ ('^shops/' || new.id::text || '/[A-Za-z0-9_-]+\.(mp4|mov)$') then
    perform public.souki_error('Vidéo invalide.', 'BAD_CLIP');
  end if;
  if tg_op = 'INSERT' or new.clip_path is distinct from old.clip_path then
    new.clip_updated_at := case when new.clip_path is null then null else now() end;
  end if;
  return new;
end $$;
drop trigger if exists shops_clip_guard on public.shops;
create trigger shops_clip_guard before insert or update on public.shops
  for each row execute function public.guard_shop_clip();

-- Sans compte, on voit aussi la vidéo
grant select (clip_path) on public.shops to anon;

-- Stockage : lisible par tous, chaque commerçant écrit seulement dans son dossier
insert into storage.buckets (id, name, public) values ('clips', 'clips', true)
on conflict (id) do update set public = true;
drop policy if exists clips_insert on storage.objects;
create policy clips_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'clips' and (storage.foldername(name))[1] = 'shops'
              and (storage.foldername(name))[2] = public.my_shop_id()::text);
drop policy if exists clips_delete on storage.objects;
create policy clips_delete on storage.objects for delete to authenticated
  using (bucket_id = 'clips' and (((storage.foldername(name))[1] = 'shops'
              and (storage.foldername(name))[2] = public.my_shop_id()::text) or public.is_admin()));
drop policy if exists clips_select on storage.objects;
create policy clips_select on storage.objects for select
  using (bucket_id = 'clips');

-- Signalement d'une vidéo
alter table public.reports drop constraint if exists reports_kind_check;
alter table public.reports add constraint reports_kind_check check (kind in ('prix', 'halal', 'achat', 'photo', 'video', 'autre'));
create or replace function public.report_create(p_shop_id uuid, p_kind text, p_body text, p_product_id int default null)
returns bigint language plpgsql security definer set search_path = public as $$
declare v_id bigint;
begin
  perform public.require_login();
  if p_kind not in ('prix', 'halal', 'photo', 'video', 'autre') then
    perform public.souki_error('Type de signalement invalide.', 'BAD_KIND');
  end if;
  if p_body is null or char_length(btrim(p_body)) not between 3 and 500 then
    perform public.souki_error('Décrivez le problème (3 à 500 caractères).', 'BAD_BODY');
  end if;
  if not exists (select 1 from public.shops where id = p_shop_id) then
    perform public.souki_error('Commerce introuvable.', 'NOT_FOUND');
  end if;
  if (select count(*) from public.reports where user_id = auth.uid() and created_at > now() - interval '1 day') >= 10 then
    perform public.souki_error('Trop de signalements aujourd''hui.', 'TOO_MANY');
  end if;
  insert into public.reports (user_id, shop_id, product_id, kind, body)
  values (auth.uid(), p_shop_id,
          (select id from public.products where id = p_product_id and shop_id = p_shop_id),
          p_kind, btrim(p_body))
  returning id into v_id;
  return v_id;
end $$;

-- Le fondateur retire une vidéo (trompeuse ou choquante)
create or replace function public.admin_remove_shop_clip(p_shop_id uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  perform public.require_admin();
  update public.shops set clip_path = null where id = p_shop_id and clip_path is not null;
  if not found then
    perform public.souki_error('Vidéo introuvable.', 'NOT_FOUND');
  end if;
  update public.reports set status = 'done' where shop_id = p_shop_id and kind = 'video' and status = 'open';
end $$;

revoke execute on function public.admin_remove_shop_clip(uuid) from public, anon;
grant execute on function public.admin_remove_shop_clip(uuid) to authenticated;

commit;
