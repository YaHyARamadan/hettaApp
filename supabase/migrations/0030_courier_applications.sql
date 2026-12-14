-- 0030: "Register as a partner" (review meeting, 6 Dec 2026). A customer
-- applies to deliver with Hetta: how they move (on foot, bicycle, motorcycle
-- or car), who they are, photos of their ID card and, for a motorcycle or a
-- car, the driving and vehicle licenses. The main admin reads the papers and
-- approves (the account becomes a rider) or rejects with a reason.
--
-- The ID photos are the most private data the app holds: they sit in a
-- private bucket, each user writes only into their own folder, and only the
-- applicant and the main admin can read them. Deleting the account deletes
-- the application too.
--
-- Adds a table, a bucket and functions, re-creates the two account deletion
-- functions with one more line each, and widens the notification types. No
-- row is changed or removed. Safe to run more than once.

-- ───────────── Applications
create table if not exists public.courier_applications (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  vehicle text not null check (vehicle in ('walking', 'bicycle', 'motorcycle', 'car')),
  full_name text not null check (char_length(full_name) between 2 and 80),
  phone text not null check (phone ~ '^\+?[0-9]{8,15}$'),
  address text not null check (char_length(address) between 3 and 200),
  city text not null check (char_length(city) between 2 and 60),
  age int not null check (age between 18 and 70),
  is_student boolean not null default false,
  id_front text not null check (id_front <> ''),
  id_back text not null check (id_back <> ''),
  driving_license text not null default '',
  vehicle_license text not null default '',
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  reject_reason text not null default '' check (char_length(reject_reason) <= 300),
  reviewed_by uuid references auth.users (id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  -- A motorcycle or a car needs both licenses.
  constraint courier_applications_licenses check (
    vehicle in ('walking', 'bicycle') or (driving_license <> '' and vehicle_license <> '')
  )
);
-- One application under review per person; after a rejection they may apply again.
create unique index if not exists courier_applications_one_pending
  on public.courier_applications (user_id) where status = 'pending';
create index if not exists courier_applications_by_status
  on public.courier_applications (status, created_at desc);

alter table public.courier_applications enable row level security;
-- Written only through the functions below.
revoke insert, update, delete on public.courier_applications from anon, authenticated;
drop policy if exists "own application or the main admin" on public.courier_applications;
create policy "own application or the main admin" on public.courier_applications
  for select to authenticated using (user_id = auth.uid() or public.is_owner_admin());

drop trigger if exists courier_applications_active_actor on public.courier_applications;
create trigger courier_applications_active_actor before insert on public.courier_applications
  for each row execute function public.assert_active_actor();

-- ───────────── The papers: a private bucket
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('courier-docs', 'courier-docs', false, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update
  set public = false, file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Each upload goes to '<user id>/<unique name>', so nothing is replaced and
-- no update or delete policy is needed.
drop policy if exists "users add their own courier papers" on storage.objects;
create policy "users add their own courier papers" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'courier-docs' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "own courier papers or the main admin" on storage.objects;
create policy "own courier papers or the main admin" on storage.objects
  for select to authenticated
  using (bucket_id = 'courier-docs'
         and ((storage.foldername(name))[1] = auth.uid()::text or public.is_owner_admin()));

-- True when [path] is a picture [who] uploaded to the bucket.
create or replace function public.courier_paper_ok(path text, who uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select coalesce(path, '') <> ''
     and left(path, 37) = who::text || '/'
     and exists (select 1 from storage.objects o where o.bucket_id = 'courier-docs' and o.name = path);
$$;
revoke all on function public.courier_paper_ok(text, uuid) from public, anon, authenticated;

-- ───────────── Notifications: to the applicant, and to the main admin
alter table public.notifications drop constraint if exists notifications_type_check;
alter table public.notifications add constraint notifications_type_check
  check (type in ('offer', 'order', 'reward', 'welcome', 'restaurant', 'maintenance', 'rate',
                  'support', 'partner', 'review'));

-- ───────────── Applying
create or replace function public.submit_courier_application(
  vehicle text, full_name text, phone text, address text, city text, age int,
  is_student boolean, id_front text, id_back text,
  driving_license text default '', vehicle_license text default ''
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  v text := lower(trim(coalesce(submit_courier_application.vehicle, '')));
  motor boolean;
  new_id bigint;
begin
  if me is null then raise exception 'not signed in'; end if;
  if public.my_role() <> 'customer' then raise exception 'only customers can apply'; end if;
  if exists (select 1 from public.courier_applications a where a.user_id = me and a.status = 'pending') then
    raise exception 'application already under review';
  end if;
  if v not in ('walking', 'bicycle', 'motorcycle', 'car') then raise exception 'invalid vehicle'; end if;
  motor := v in ('motorcycle', 'car');
  if not public.courier_paper_ok(submit_courier_application.id_front, me)
     or not public.courier_paper_ok(submit_courier_application.id_back, me) then
    raise exception 'ID card photos missing';
  end if;
  if motor and (not public.courier_paper_ok(submit_courier_application.driving_license, me)
                or not public.courier_paper_ok(submit_courier_application.vehicle_license, me)) then
    raise exception 'licenses missing';
  end if;

  insert into public.courier_applications (
    user_id, vehicle, full_name, phone, address, city, age, is_student,
    id_front, id_back, driving_license, vehicle_license
  ) values (
    me, v,
    left(trim(coalesce(submit_courier_application.full_name, '')), 80),
    regexp_replace(coalesce(submit_courier_application.phone, ''), '[\s-]', '', 'g'),
    left(trim(coalesce(submit_courier_application.address, '')), 200),
    left(trim(coalesce(submit_courier_application.city, '')), 60),
    submit_courier_application.age,
    coalesce(submit_courier_application.is_student, false),
    submit_courier_application.id_front,
    submit_courier_application.id_back,
    case when motor then submit_courier_application.driving_license else '' end,
    case when motor then submit_courier_application.vehicle_license else '' end
  ) returning id into new_id;

  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  select p.id, 'review',
         'New partner application', 'طلب انضمام جديد',
         'Someone wants to deliver with Hetta. Open the dashboard to review it.',
         'في حد عايز يشتغل مندوب مع حتة. افتح لوحة التحكم وراجع الطلب.'
  from public.profiles p
  where p.role = 'admin' and coalesce(p.account_status, 'active') = 'active';
  return new_id;
end;
$$;
revoke all on function public.submit_courier_application(text, text, text, text, text, int, boolean, text, text, text, text) from public, anon;
grant execute on function public.submit_courier_application(text, text, text, text, text, int, boolean, text, text, text, text) to authenticated;

-- ───────────── Reviewing: the main admin
create or replace function public.admin_courier_applications(
  status_filter text default 'pending', max_rows int default 100
) returns table (
  id bigint, user_id uuid, email text, vehicle text, full_name text, phone text,
  address text, city text, age int, is_student boolean, id_front text, id_back text,
  driving_license text, vehicle_license text, status text, reject_reason text,
  created_at timestamptz, reviewed_at timestamptz
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_owner_admin() then raise exception 'not allowed'; end if;
  return query
    select a.id, a.user_id, coalesce(u.email::text, ''), a.vehicle, a.full_name, a.phone,
           a.address, a.city, a.age, a.is_student, a.id_front, a.id_back,
           a.driving_license, a.vehicle_license, a.status, a.reject_reason,
           a.created_at, a.reviewed_at
    from public.courier_applications a
    left join auth.users u on u.id = a.user_id
    where case coalesce(status_filter, 'pending')
            when 'pending' then a.status = 'pending'
            when 'reviewed' then a.status <> 'pending'
            else true
          end
    order by (a.status = 'pending') desc,
             case when a.status = 'pending' then a.created_at end asc,
             coalesce(a.reviewed_at, a.created_at) desc
    limit least(greatest(coalesce(max_rows, 100), 1), 300);
end;
$$;
revoke all on function public.admin_courier_applications(text, int) from public, anon;
grant execute on function public.admin_courier_applications(text, int) to authenticated;

-- Approving makes the account a rider (and fills an empty name, phone or
-- city on the profile from the application). It never touches an account
-- that is no longer a customer, so it cannot demote staff.
create or replace function public.admin_review_courier_application(
  application_id bigint, approve boolean, reason text default ''
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  a public.courier_applications%rowtype;
  why text := left(trim(coalesce(reason, '')), 300);
begin
  if not public.is_owner_admin() then raise exception 'not allowed'; end if;
  select * into a from public.courier_applications x where x.id = application_id for update;
  if not found then raise exception 'no such application'; end if;
  if a.status <> 'pending' then raise exception 'already reviewed'; end if;

  if approve then
    update public.profiles p
    set role = 'rider',
        full_name = case when trim(p.full_name) = '' then a.full_name else p.full_name end,
        phone = case when trim(p.phone) = '' then a.phone else p.phone end,
        city = case when trim(p.city) = '' then a.city else p.city end
    where p.id = a.user_id and p.role = 'customer' and coalesce(p.account_status, 'active') = 'active';
    if not found then raise exception 'account is not an active customer'; end if;
  elsif char_length(why) < 3 then
    raise exception 'reason required';
  end if;

  update public.courier_applications x
  set status = case when approve then 'approved' else 'rejected' end,
      reject_reason = case when approve then '' else why end,
      reviewed_by = auth.uid(), reviewed_at = now()
  where x.id = a.id;

  insert into public.admin_audit (action, target_user, details)
  values (case when approve then 'courier_approved' else 'courier_rejected' end, a.user_id,
          jsonb_build_object('application', a.id, 'vehicle', a.vehicle, 'reason', why));

  insert into public.notifications (user_id, type, title_en, title_ar, body_en, body_ar)
  values (a.user_id, 'partner',
          case when approve then 'Welcome to the Hetta riders!' else 'About your partner application' end,
          case when approve then 'أهلاً بيك في مناديب حتة!' else 'بخصوص طلب انضمامك' end,
          case when approve then 'Your application was approved. Open the app to start delivering.'
               else 'Your application was not approved: ' || why end,
          case when approve then 'طلبك اتقبل. افتح التطبيق وابدأ توصّل.'
               else 'طلبك ماتقبلش: ' || why end);
end;
$$;
revoke all on function public.admin_review_courier_application(bigint, boolean, text) from public, anon;
grant execute on function public.admin_review_courier_application(bigint, boolean, text) to authenticated;

-- ───────────── Deleting an account deletes its application
-- The pictures go too when the database allows it; when Storage refuses a
-- direct delete, the rows still go and the files stay unreadable to anyone
-- but the main admin.
create or replace function public.forget_courier_application(who uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  delete from public.courier_applications a where a.user_id = who;
  begin
    delete from storage.objects o
    where o.bucket_id = 'courier-docs' and (storage.foldername(o.name))[1] = who::text;
  exception when others then
    null;
  end;
end;
$$;
revoke all on function public.forget_courier_application(uuid) from public, anon, authenticated;

-- Same as 0026, plus the line that forgets the application.
create or replace function public.admin_delete_account(target uuid, reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  who text;
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if target = auth.uid() then raise exception 'not on your own account'; end if;
  if exists (select 1 from public.profiles p where p.id = target and p.role = 'admin') then
    raise exception 'admins cannot be deleted';
  end if;
  if exists (select 1 from public.orders o
             where (o.rider_id = target or o.user_id = target)
               and o.status in ('pending', 'preparing', 'onTheWay')) then
    raise exception 'account has open orders';
  end if;
  select u.email into who from auth.users u where u.id = target;
  if who is null then raise exception 'no such account'; end if;

  insert into public.admin_audit (action, target_user, details)
  values ('delete_account', target, jsonb_build_object('email', who, 'reason', reason));

  update public.profiles p
  set full_name = 'Deleted account', phone = '', city = '', avatar_url = '',
      account_status = 'banned', status_reason = left('Deleted: ' || coalesce(reason, ''), 300),
      status_changed_at = now()
  where p.id = target;
  delete from public.addresses a where a.user_id = target;
  perform public.forget_courier_application(target);
  delete from auth.sessions s where s.user_id = target;
  delete from auth.identities i where i.user_id = target;
  update auth.users u
  set email = 'deleted+' || u.id || '@hetta.invalid', phone = null,
      encrypted_password = '', banned_until = 'infinity',
      raw_user_meta_data = '{}'::jsonb
  where u.id = target;
end;
$$;
revoke all on function public.admin_delete_account(uuid, text) from public, anon;
grant execute on function public.admin_delete_account(uuid, text) to authenticated;

-- Same as 0026, plus the line that forgets the application.
create or replace function public.delete_my_account(reason text default '')
returns void language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
begin
  if me is null then raise exception 'not signed in'; end if;
  if exists (select 1 from public.profiles p where p.id = me and p.role = 'admin') then
    raise exception 'admins cannot be deleted';
  end if;
  if exists (select 1 from public.orders o
             where (o.rider_id = me or o.user_id = me)
               and o.status in ('pending', 'preparing', 'onTheWay')) then
    raise exception 'account has open orders';
  end if;
  insert into public.admin_audit (actor_id, action, target_user, details)
  values (me, 'delete_own_account', me, jsonb_build_object(
    'email', (select u.email from auth.users u where u.id = me), 'reason', left(coalesce(reason, ''), 300)));
  update public.profiles p
  set full_name = 'Deleted account', phone = '', city = '', avatar_url = '',
      account_status = 'banned', status_reason = 'Deleted by the owner', status_changed_at = now()
  where p.id = me;
  delete from public.addresses a where a.user_id = me;
  perform public.forget_courier_application(me);
  delete from auth.sessions s where s.user_id = me;
  delete from auth.identities i where i.user_id = me;
  update auth.users u
  set email = 'deleted+' || u.id || '@hetta.invalid', phone = null,
      encrypted_password = '', banned_until = 'infinity',
      raw_user_meta_data = '{}'::jsonb
  where u.id = me;
end;
$$;
revoke all on function public.delete_my_account(text) from public, anon;
grant execute on function public.delete_my_account(text) to authenticated;
