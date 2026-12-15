-- Tombdo : notifications FCM Android + PWA
-- À exécuter dans Supabase SQL Editor après avoir configuré les secrets Vault
-- décrits dans supabase/NOTIFICATIONS_SETUP.md.

create extension if not exists pg_net;

create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

create table if not exists public.push_tokens (
  token text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  platform text not null default 'unknown'
    check (platform in ('android', 'web', 'unknown')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.push_tokens
  add column if not exists platform text not null default 'unknown'
    check (platform in ('android', 'web', 'unknown'));
alter table public.push_tokens
  add column if not exists created_at timestamptz not null default now();
alter table public.push_tokens
  add column if not exists updated_at timestamptz not null default now();

alter table public.admins enable row level security;
alter table public.push_tokens enable row level security;

drop policy if exists admins_select_own on public.admins;
create policy admins_select_own on public.admins
  for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists push_tokens_select_own on public.push_tokens;
drop policy if exists push_tokens_insert_own on public.push_tokens;
drop policy if exists push_tokens_update_own on public.push_tokens;
drop policy if exists push_tokens_delete_own on public.push_tokens;
create policy push_tokens_select_own on public.push_tokens
  for select to authenticated using (user_id = (select auth.uid()));
create policy push_tokens_insert_own on public.push_tokens
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy push_tokens_update_own on public.push_tokens
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
create policy push_tokens_delete_own on public.push_tokens
  for delete to authenticated using (user_id = (select auth.uid()));

grant select on public.admins to authenticated;
grant select, insert, update, delete on public.push_tokens to authenticated;
grant select, delete on public.admins, public.push_tokens to service_role;

-- Enregistre le compte administrateur Tombdo identifié par son numéro de connexion.
-- Vérifie que ce compte existe dans Authentication > Users avant l'exécution.
insert into public.admins (user_id)
select id from auth.users where lower(email) = '243845755780@tombdo.app'
on conflict (user_id) do nothing;

-- Secrets lus côté serveur par le trigger :
-- TOMBDO_SUPABASE_URL, TOMBDO_WEBHOOK_SECRET, TOMBDO_APP_URL.
-- Les valeurs doivent être créées dans Supabase Vault (voir guide).
create or replace function public.notify_admin_new_order()
returns trigger
language plpgsql
security definer
set search_path = public, net, vault
as $$
declare
  v_supabase_url text;
  v_webhook_secret text;
begin
  select decrypted_secret into v_supabase_url
  from vault.decrypted_secrets where name = 'TOMBDO_SUPABASE_URL' limit 1;

  select decrypted_secret into v_webhook_secret
  from vault.decrypted_secrets where name = 'TOMBDO_WEBHOOK_SECRET' limit 1;

  if v_supabase_url is null or v_webhook_secret is null then
    raise warning 'Tombdo push: secrets Vault absents, aucune notification envoyée.';
    return new;
  end if;

  perform net.http_post(
    url := rtrim(v_supabase_url, '/') || '/functions/v1/notify-order',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-webhook-secret', v_webhook_secret
    ),
    body := jsonb_build_object('record', to_jsonb(new)),
    timeout_milliseconds := 10000
  );
  return new;
end;
$$;

drop trigger if exists trg_notify_admin_new_order on public.commandes;
create trigger trg_notify_admin_new_order
  after insert on public.commandes
  for each row execute function public.notify_admin_new_order();
