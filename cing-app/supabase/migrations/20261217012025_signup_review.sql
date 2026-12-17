-- 平台審核：新註冊的房東／清潔員都是 pending，審核通過才能使用
alter table public.profiles
  add column if not exists status text not null default 'pending'
    check (status in ('pending','approved','rejected','suspended')),
  add column if not exists review_note text,
  add column if not exists reviewed_at timestamptz;

-- 既有的示範帳號直接通過
update public.profiles set status = 'approved', reviewed_at = now() where status = 'pending';

-- 註冊時只允許自選 host / cleaner；一律 pending
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_role text := new.raw_user_meta_data ->> 'role';
begin
  if v_role is null or v_role not in ('host','cleaner') then
    v_role := 'host';
  end if;
  insert into public.profiles (id, role, name, phone, status)
  values (
    new.id,
    v_role,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'name'), ''), split_part(new.email, '@', 1)),
    nullif(trim(new.raw_user_meta_data ->> 'phone'), ''),
    'pending'
  );
  return new;
end $$;
revoke all on function public.handle_new_user() from anon, authenticated, public;

-- 使用者只能改自己的基本資料，不能改 role / status / 審核欄位
revoke update on public.profiles from authenticated, anon;
grant update (name, phone, avatar_url, fcm_token) on public.profiles to authenticated;
revoke insert on public.profiles from authenticated, anon;

-- 是否已通過審核
create or replace function private.is_approved()
returns boolean language sql security definer stable set search_path = public, private as $$
  select exists (select 1 from profiles where id = auth.uid() and status = 'approved');
$$;
revoke all on function private.is_approved() from anon, public;
grant execute on function private.is_approved() to authenticated;

-- 未通過審核：業務資料一律看不到、改不了（restrictive = 與其他 policy 取 AND）
do $$
declare t text;
begin
  foreach t in array array['properties','bookings','cleaning_jobs','cleaning_briefs',
                           'cleaning_areas','conversations','messages','device_logs'] loop
    execute format('drop policy if exists %I on public.%I', t || '_approved_only', t);
    execute format(
      'create policy %I on public.%I as restrictive for all to authenticated
         using (private.is_approved()) with check (private.is_approved())',
      t || '_approved_only', t);
  end loop;
end $$;

-- RPC 也要擋（security definer 會繞過 RLS）
create or replace function private.require_approved()
returns void language plpgsql security definer stable set search_path = public, private as $$
begin
  if not private.is_approved() then
    raise exception 'account is pending review' using errcode = '42501';
  end if;
end $$;
revoke all on function private.require_approved() from anon, public;
grant execute on function private.require_approved() to authenticated;

do $$
declare f text;
begin
  foreach f in array array['accept_job(uuid)','cancel_job(uuid)','submit_cleaning(uuid, jsonb)',
                           'review_job(uuid, jsonb, text)','submit_brief(uuid, jsonb)'] loop
    execute format('alter function public.%s set search_path = public, private', f);
  end loop;
end $$;
