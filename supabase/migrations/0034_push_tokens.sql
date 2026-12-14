-- 0034: push notifications through Firebase Cloud Messaging.
--
-- Each signed-in device registers its FCM token (one row per device; a
-- device that signs in to another account moves to it). Every new row in
-- public.notifications calls the "push" Edge Function with its id only;
-- the function reads the row with the service role, sends it to the
-- user's devices in their language (or to the all-ar / all-en topics for
-- a message to everyone) and marks it pushed, so a repeated call sends
-- nothing twice.
--
-- Nothing is sent until app_settings.push_url names the deployed function,
-- so this migration is safe to run before Firebase is set up.

create table if not exists public.device_tokens (
  token text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  platform text not null default 'android'
    check (platform in ('android', 'ios', 'web')),
  lang text not null default 'ar' check (lang in ('ar', 'en')),
  updated_at timestamptz not null default now()
);

create index if not exists device_tokens_user_idx on public.device_tokens (user_id);

alter table public.device_tokens enable row level security;

drop policy if exists "device_tokens own" on public.device_tokens;
create policy "device_tokens own" on public.device_tokens
  for select to authenticated using (user_id = auth.uid());

-- Registers (or moves) this device's token to the signed-in user.
create or replace function public.register_device_token(
  token text,
  platform text default 'android',
  lang text default 'ar'
) returns void
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'not allowed'; end if;
  if coalesce(length(register_device_token.token), 0) not between 20 and 4096 then
    raise exception 'invalid token';
  end if;
  insert into public.device_tokens as d (token, user_id, platform, lang, updated_at)
  values (
    register_device_token.token,
    auth.uid(),
    case when register_device_token.platform in ('android', 'ios', 'web')
         then register_device_token.platform else 'android' end,
    case when register_device_token.lang = 'en' then 'en' else 'ar' end,
    now()
  )
  on conflict on constraint device_tokens_pkey do update
    set user_id = excluded.user_id,
        platform = excluded.platform,
        lang = excluded.lang,
        updated_at = now();
end;
$$;

-- Signing out: this device gets no more pushes for the account.
create or replace function public.unregister_device_token(token text) returns void
language plpgsql security definer set search_path = public as $$
begin
  delete from public.device_tokens d
  where d.token = unregister_device_token.token and d.user_id = auth.uid();
end;
$$;

revoke all on function public.register_device_token(text, text, text) from public, anon;
revoke all on function public.unregister_device_token(text) from public, anon;
grant execute on function public.register_device_token(text, text, text) to authenticated;
grant execute on function public.unregister_device_token(text) to authenticated;

-- When a notification was pushed (null: not yet).
alter table public.notifications add column if not exists pushed_at timestamptz;

-- Where the "push" Edge Function lives; null sends nothing.
alter table public.app_settings add column if not exists push_url text;

create extension if not exists pg_net;

create or replace function public.notification_push() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  target text := (select s.push_url from public.app_settings s limit 1);
begin
  if target is not null and target like 'https://%' then
    perform net.http_post(
      url := target,
      body := jsonb_build_object('id', new.id),
      headers := '{"Content-Type": "application/json"}'::jsonb
    );
  end if;
  return new;
end;
$$;

revoke all on function public.notification_push() from public, anon, authenticated;

drop trigger if exists notifications_push on public.notifications;
create trigger notifications_push
  after insert on public.notifications
  for each row execute function public.notification_push();
