-- PSTS hardening patch
-- Apply after 0002_rls_and_policies.sql

-- 1) Enforce verified staff access at role-resolution layer.
create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select u.role
  from public.users u
  where u.id = auth.uid()
    and u.is_active = true
    and (
      u.role = 'parent'
      or u.role = 'headmistress'
      or u.is_verified = true
    );
$$;

create or replace function public.current_user_school_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select u.school_id
  from public.users u
  where u.id = auth.uid()
    and u.is_active = true
    and (
      u.role = 'parent'
      or u.role = 'headmistress'
      or u.is_verified = true
    );
$$;

-- 2) Block self-service privilege escalation by column guard trigger.
create or replace function public.prevent_self_privilege_escalation()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() = old.id and public.current_user_role() <> 'headmistress' then
    if new.role is distinct from old.role
      or new.school_id is distinct from old.school_id
      or new.is_verified is distinct from old.is_verified
      or new.verified_by_user_id is distinct from old.verified_by_user_id
      or new.verified_at is distinct from old.verified_at
      or new.is_active is distinct from old.is_active
      or new.staff_id is distinct from old.staff_id
    then
      raise exception 'Self-service update cannot change privileged fields';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_users_self_guard on public.users;
create trigger trg_users_self_guard
before update on public.users
for each row execute function public.prevent_self_privilege_escalation();

-- 2b) Harden user creation/update governance.
drop policy if exists users_insert_policy on public.users;
create policy users_insert_policy
on public.users
for insert
with check (
  school_id = public.current_user_school_id()
  and (
    (
      public.is_headmistress()
    )
    or (
      (public.is_academic_admin() or public.is_finance_admin())
      and role in ('teacher', 'parent', 'welfare_admin', 'finance_admin', 'academic_admin')
      and is_verified = false
      and verified_by_user_id is null
      and verified_at is null
    )
  )
);

drop policy if exists users_update_policy on public.users;
create policy users_update_policy
on public.users
for update
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or id = auth.uid()
  )
)
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or id = auth.uid()
  )
);

-- 3) Enforce tenant integrity with school-consistent relational constraints.
create unique index if not exists ux_users_id_school on public.users (id, school_id);
create unique index if not exists ux_students_id_school on public.students (id, school_id);
create unique index if not exists ux_welfare_logs_id_school on public.welfare_logs (id, school_id);
create unique index if not exists ux_voluntary_types_id_school on public.voluntary_contribution_types (id, school_id);

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'fk_parent_links_parent_school'
  ) then
    alter table public.parent_student_links
      add constraint fk_parent_links_parent_school
      foreign key (parent_user_id, school_id)
      references public.users (id, school_id)
      on delete cascade;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_parent_links_student_school'
  ) then
    alter table public.parent_student_links
      add constraint fk_parent_links_student_school
      foreign key (student_id, school_id)
      references public.students (id, school_id)
      on delete cascade;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_assignments_teacher_school'
  ) then
    alter table public.teacher_class_assignments
      add constraint fk_assignments_teacher_school
      foreign key (teacher_user_id, school_id)
      references public.users (id, school_id)
      on delete cascade;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_attendance_student_school'
  ) then
    alter table public.attendance_records
      add constraint fk_attendance_student_school
      foreign key (student_id, school_id)
      references public.students (id, school_id)
      on delete cascade;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_attendance_marker_school'
  ) then
    alter table public.attendance_records
      add constraint fk_attendance_marker_school
      foreign key (marked_by_user_id, school_id)
      references public.users (id, school_id)
      on delete restrict;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_sba_student_school'
  ) then
    alter table public.sba_records
      add constraint fk_sba_student_school
      foreign key (student_id, school_id)
      references public.students (id, school_id)
      on delete cascade;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_sba_teacher_school'
  ) then
    alter table public.sba_records
      add constraint fk_sba_teacher_school
      foreign key (entered_by_user_id, school_id)
      references public.users (id, school_id)
      on delete restrict;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_welfare_student_school'
  ) then
    alter table public.welfare_logs
      add constraint fk_welfare_student_school
      foreign key (student_id, school_id)
      references public.students (id, school_id)
      on delete cascade;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_welfare_recorder_school'
  ) then
    alter table public.welfare_logs
      add constraint fk_welfare_recorder_school
      foreign key (recorded_by_user_id, school_id)
      references public.users (id, school_id)
      on delete restrict;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_voice_student_school'
  ) then
    alter table public.voice_notes
      add constraint fk_voice_student_school
      foreign key (student_id, school_id)
      references public.students (id, school_id)
      on delete cascade;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_voice_uploader_school'
  ) then
    alter table public.voice_notes
      add constraint fk_voice_uploader_school
      foreign key (uploaded_by_user_id, school_id)
      references public.users (id, school_id)
      on delete restrict;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_voice_welfare_school'
  ) then
    alter table public.voice_notes
      add constraint fk_voice_welfare_school
      foreign key (welfare_log_id, school_id)
      references public.welfare_logs (id, school_id)
      on delete set null;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_transactions_student_school'
  ) then
    alter table public.transactions
      add constraint fk_transactions_student_school
      foreign key (student_id, school_id)
      references public.students (id, school_id)
      on delete restrict;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_transactions_type_school'
  ) then
    alter table public.transactions
      add constraint fk_transactions_type_school
      foreign key (contribution_type_id, school_id)
      references public.voluntary_contribution_types (id, school_id)
      on delete restrict;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_transactions_initiator_school'
  ) then
    alter table public.transactions
      add constraint fk_transactions_initiator_school
      foreign key (initiated_by_user_id, school_id)
      references public.users (id, school_id)
      on delete restrict;
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'fk_parent_invites_student_school'
  ) then
    alter table public.parent_invites
      add constraint fk_parent_invites_student_school
      foreign key (student_id, school_id)
      references public.students (id, school_id)
      on delete cascade;
  end if;
end $$;

-- 4) Implement automatic parent access deactivation on status transitions.
create or replace function public.deactivate_parent_links_on_student_exit()
returns trigger
language plpgsql
as $$
begin
  if new.status in ('transferred', 'inactive', 'graduated')
     and old.status is distinct from new.status then
    update public.parent_student_links
      set is_active = false
    where student_id = new.id
      and school_id = new.school_id
      and is_active = true;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_students_deactivate_parent_links on public.students;
create trigger trg_students_deactivate_parent_links
after update of status on public.students
for each row execute function public.deactivate_parent_links_on_student_exit();

-- 5) Tighten teacher SBA write scope to assigned class/form and subject.
create or replace function public.can_teacher_write_sba(p_student_id uuid, p_subject text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.students s
    join public.teacher_class_assignments tca
      on tca.school_id = s.school_id
     and tca.teacher_user_id = auth.uid()
     and tca.is_active = true
    where s.id = p_student_id
      and s.school_id = public.current_user_school_id()
      and (
        tca.form_level = s.form_level
        or tca.class_label = s.form_level
      )
      and (
        tca.subject_name is null
        or tca.subject_name = p_subject
      )
  );
$$;

drop policy if exists sba_write_policy on public.sba_records;
create policy sba_write_policy
on public.sba_records
for insert
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or (
      public.is_teacher()
      and entered_by_user_id = auth.uid()
      and public.can_teacher_write_sba(student_id, subject_name)
    )
  )
);

drop policy if exists sba_update_policy on public.sba_records;
create policy sba_update_policy
on public.sba_records
for update
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or (
      entered_by_user_id = auth.uid()
      and public.can_teacher_write_sba(student_id, subject_name)
    )
  )
)
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or (
      entered_by_user_id = auth.uid()
      and public.can_teacher_write_sba(student_id, subject_name)
    )
  )
);

-- 6) Governance hardening: finance can draft but cannot approve prospectus or contribution types.
drop policy if exists prospectus_insert_policy on public.approved_prospectus_items;
drop policy if exists prospectus_update_policy on public.approved_prospectus_items;

create policy prospectus_insert_headmistress_policy
on public.approved_prospectus_items
for insert
with check (
  school_id = public.current_user_school_id()
  and public.is_headmistress()
);

create policy prospectus_insert_finance_draft_policy
on public.approved_prospectus_items
for insert
with check (
  school_id = public.current_user_school_id()
  and public.is_finance_admin()
  and is_approved = false
  and approved_by_user_id is null
  and approved_at is null
);

create policy prospectus_update_headmistress_policy
on public.approved_prospectus_items
for update
using (
  school_id = public.current_user_school_id()
  and public.is_headmistress()
)
with check (
  school_id = public.current_user_school_id()
  and public.is_headmistress()
);

create policy prospectus_update_finance_draft_policy
on public.approved_prospectus_items
for update
using (
  school_id = public.current_user_school_id()
  and public.is_finance_admin()
)
with check (
  school_id = public.current_user_school_id()
  and public.is_finance_admin()
  and is_approved = false
  and approved_by_user_id is null
  and approved_at is null
);

drop policy if exists voluntary_types_insert_policy on public.voluntary_contribution_types;
drop policy if exists voluntary_types_update_policy on public.voluntary_contribution_types;

create policy voluntary_types_insert_headmistress_policy
on public.voluntary_contribution_types
for insert
with check (
  school_id = public.current_user_school_id()
  and public.is_headmistress()
);

create policy voluntary_types_insert_finance_draft_policy
on public.voluntary_contribution_types
for insert
with check (
  school_id = public.current_user_school_id()
  and public.is_finance_admin()
  and approval_status = 'draft'
  and approved_by_user_id is null
  and approved_at is null
);

create policy voluntary_types_update_headmistress_policy
on public.voluntary_contribution_types
for update
using (
  school_id = public.current_user_school_id()
  and public.is_headmistress()
)
with check (
  school_id = public.current_user_school_id()
  and public.is_headmistress()
);

create policy voluntary_types_update_finance_draft_policy
on public.voluntary_contribution_types
for update
using (
  school_id = public.current_user_school_id()
  and public.is_finance_admin()
)
with check (
  school_id = public.current_user_school_id()
  and public.is_finance_admin()
  and approval_status = 'draft'
  and approved_by_user_id is null
  and approved_at is null
);

-- 7) Anonymous concern report model support.
alter table public.welfare_logs
  add column if not exists is_anonymous_report boolean not null default false;

alter table public.welfare_logs
  add column if not exists reported_by_user_id uuid references public.users(id);

create or replace function public.set_welfare_reporter()
returns trigger
language plpgsql
as $$
begin
  if new.reported_by_user_id is null then
    new.reported_by_user_id := auth.uid();
  end if;
  return new;
end;
$$;

drop trigger if exists trg_welfare_set_reporter on public.welfare_logs;
create trigger trg_welfare_set_reporter
before insert on public.welfare_logs
for each row execute function public.set_welfare_reporter();

-- 8) Invite-code hardening: store only hash, reduce broad access.
alter table public.parent_invites
  add column if not exists invite_code_hash text;

update public.parent_invites
set invite_code_hash = encode(digest(invite_code, 'sha256'), 'hex')
where invite_code_hash is null
  and invite_code is not null;

alter table public.parent_invites
  alter column invite_code_hash set not null;

drop index if exists ux_parent_invites_code_hash;
create unique index ux_parent_invites_code_hash
  on public.parent_invites (school_id, invite_code_hash);

alter table public.parent_invites
  drop constraint if exists parent_invites_school_id_invite_code_key;

alter table public.parent_invites
  drop column if exists invite_code;

drop policy if exists parent_invites_select_policy on public.parent_invites;
create policy parent_invites_select_policy
on public.parent_invites
for select
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
  )
);

drop policy if exists parent_invites_write_policy on public.parent_invites;
create policy parent_invites_write_policy
on public.parent_invites
for insert
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
  )
);

-- Utility RPCs: create invite and redeem invite without exposing raw code in storage.
create or replace function public.create_parent_invite(
  p_student_id uuid,
  p_phone text,
  p_expires_in_minutes integer default 1440
)
returns table(invite_id uuid, invite_code text, expires_at timestamptz)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_school_id uuid;
  v_code text;
  v_expires timestamptz;
  v_invite_id uuid;
begin
  if not (public.is_headmistress() or public.is_academic_admin()) then
    raise exception 'Not authorized to create parent invites';
  end if;

  select school_id into v_school_id
  from public.students
  where id = p_student_id;

  if v_school_id is null or v_school_id <> public.current_user_school_id() then
    raise exception 'Invalid student scope for invite';
  end if;

  v_code := upper(substr(encode(gen_random_bytes(8), 'hex'), 1, 10));
  v_expires := now() + make_interval(mins => p_expires_in_minutes);

  insert into public.parent_invites (
    school_id,
    student_id,
    phone,
    invite_code_hash,
    expires_at,
    created_by_user_id
  )
  values (
    v_school_id,
    p_student_id,
    p_phone,
    encode(digest(v_code, 'sha256'), 'hex'),
    v_expires,
    auth.uid()
  )
  returning id into v_invite_id;

  return query select v_invite_id, v_code, v_expires;
end;
$$;

create or replace function public.consume_parent_invite(
  p_school_id uuid,
  p_phone text,
  p_invite_code text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_invite public.parent_invites%rowtype;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  select *
    into v_invite
  from public.parent_invites
  where school_id = p_school_id
    and phone = p_phone
    and invite_code_hash = encode(digest(p_invite_code, 'sha256'), 'hex')
    and used_at is null
    and expires_at > now()
  order by created_at desc
  limit 1;

  if v_invite.id is null then
    raise exception 'Invalid or expired invite';
  end if;

  update public.parent_invites
    set used_at = now()
  where id = v_invite.id;

  insert into public.parent_student_links (
    school_id,
    parent_user_id,
    student_id,
    relationship,
    is_primary_contact,
    is_active,
    created_by_user_id
  )
  values (
    v_invite.school_id,
    auth.uid(),
    v_invite.student_id,
    'parent',
    true,
    true,
    auth.uid()
  )
  on conflict (parent_user_id, student_id)
  do update set is_active = true;

  return v_invite.student_id;
end;
$$;

grant execute on function public.can_teacher_write_sba(uuid, text) to authenticated;
grant execute on function public.create_parent_invite(uuid, text, integer) to authenticated;
grant execute on function public.consume_parent_invite(uuid, text, text) to authenticated;

-- 9) Notification delivery traceability model.
create table if not exists public.notification_outbox (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  student_id uuid references public.students(id) on delete set null,
  channel text not null check (channel in ('sms', 'push', 'email', 'in_app')),
  recipient text not null,
  template_key text,
  payload_json jsonb not null default '{}'::jsonb,
  status text not null default 'queued' check (status in ('queued', 'sending', 'sent', 'failed', 'dead_letter')),
  provider_message_id text,
  retry_count integer not null default 0,
  next_attempt_at timestamptz,
  sent_at timestamptz,
  failure_reason text,
  created_by_user_id uuid references public.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_notification_outbox_status_attempt
  on public.notification_outbox (status, next_attempt_at);

alter table public.notification_outbox enable row level security;

drop policy if exists notification_outbox_select_policy on public.notification_outbox;
create policy notification_outbox_select_policy
on public.notification_outbox
for select
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or public.is_welfare_admin()
    or public.is_finance_admin()
  )
);

drop policy if exists notification_outbox_insert_policy on public.notification_outbox;
create policy notification_outbox_insert_policy
on public.notification_outbox
for insert
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or public.is_welfare_admin()
    or public.is_teacher()
  )
);

drop policy if exists notification_outbox_update_policy on public.notification_outbox;
create policy notification_outbox_update_policy
on public.notification_outbox
for update
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or public.is_welfare_admin()
  )
)
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or public.is_welfare_admin()
  )
);

create trigger trg_notification_outbox_updated_at
before update on public.notification_outbox
for each row execute function public.set_updated_at();

create trigger trg_audit_notification_outbox
after insert or update or delete on public.notification_outbox
for each row execute function public.log_audit();
