-- PSTS Phase 1 schema
-- Apply first

create extension if not exists pgcrypto;

create table if not exists public.schools (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  emis_code text,
  district text,
  region text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  school_id uuid not null references public.schools(id) on delete restrict,
  full_name text not null,
  role text not null check (role in (
    'headmistress',
    'finance_admin',
    'academic_admin',
    'welfare_admin',
    'teacher',
    'parent'
  )),
  staff_id text,
  phone text,
  email text,
  is_active boolean not null default true,
  is_verified boolean not null default false,
  verified_by_user_id uuid references public.users(id),
  verified_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (school_id, staff_id),
  unique (school_id, phone)
);

create table if not exists public.admission_windows (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  academic_year text not null,
  starts_on date not null,
  ends_on date not null,
  is_open boolean not null default true,
  created_by_user_id uuid references public.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (starts_on <= ends_on),
  unique (school_id, academic_year)
);

create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  admission_no text,
  full_name text not null,
  form_level text not null,
  programme text,
  house text,
  is_boarder boolean not null default false,
  status text not null default 'active' check (status in ('active', 'transferred', 'inactive', 'graduated')),
  created_by_user_id uuid references public.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (school_id, admission_no)
);

create table if not exists public.parent_student_links (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  parent_user_id uuid not null references public.users(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  relationship text,
  is_primary_contact boolean not null default false,
  is_active boolean not null default true,
  created_by_user_id uuid references public.users(id),
  created_at timestamptz not null default now(),
  unique (parent_user_id, student_id)
);

create table if not exists public.teacher_class_assignments (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  teacher_user_id uuid not null references public.users(id) on delete cascade,
  class_label text not null,
  form_level text,
  subject_name text,
  academic_year text not null,
  is_form_master boolean not null default false,
  is_active boolean not null default true,
  created_by_user_id uuid references public.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.parent_invites (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  phone text not null,
  invite_code text not null,
  expires_at timestamptz not null,
  used_at timestamptz,
  created_by_user_id uuid references public.users(id),
  created_at timestamptz not null default now(),
  unique (school_id, invite_code)
);

create table if not exists public.attendance_records (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  class_label text not null,
  marked_by_user_id uuid not null references public.users(id),
  attendance_date date not null,
  status text not null check (status in ('present', 'absent', 'late', 'excused')),
  comment text,
  sync_source text not null default 'mobile',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (student_id, class_label, attendance_date)
);

create table if not exists public.sba_records (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  subject_name text not null,
  term_name text not null,
  score numeric(5,2),
  comment text,
  entered_by_user_id uuid not null references public.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.welfare_logs (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  log_type text not null check (log_type in ('dorm', 'feeding', 'health', 'chaplain', 'concern')),
  severity text not null default 'info' check (severity in ('info', 'warning', 'urgent')),
  title text not null,
  details text,
  recorded_by_user_id uuid not null references public.users(id),
  requires_parent_alert boolean not null default false,
  occurred_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.voice_notes (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  welfare_log_id uuid references public.welfare_logs(id) on delete set null,
  storage_path text not null,
  language_code text not null default 'tw-GH',
  uploaded_by_user_id uuid not null references public.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.approved_prospectus_items (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  item_name text not null,
  category text not null,
  item_type text not null check (item_type in ('compulsory', 'optional')),
  source_year text not null,
  is_approved boolean not null default false,
  approved_by_user_id uuid references public.users(id),
  approved_at timestamptz,
  created_by_user_id uuid references public.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.voluntary_contribution_types (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  title text not null,
  description text,
  approval_status text not null default 'draft' check (approval_status in ('draft', 'approved', 'disabled')),
  approved_by_user_id uuid references public.users(id),
  approved_at timestamptz,
  created_by_user_id uuid references public.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete restrict,
  contribution_type_id uuid not null references public.voluntary_contribution_types(id) on delete restrict,
  amount numeric(12,2) not null check (amount > 0),
  currency_code text not null default 'GHS',
  payment_channel text,
  external_reference text,
  receipt_url text,
  status text not null default 'pending' check (status in ('pending', 'paid', 'failed', 'reversed')),
  initiated_by_user_id uuid not null references public.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  school_id uuid not null references public.schools(id) on delete cascade,
  actor_user_id uuid references public.users(id),
  action text not null,
  entity_name text not null,
  entity_id uuid,
  previous_state_json jsonb,
  new_state_json jsonb,
  metadata_json jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_users_school_role on public.users (school_id, role);
create index if not exists idx_students_school_form on public.students (school_id, form_level);
create index if not exists idx_parent_links_parent on public.parent_student_links (parent_user_id) where is_active = true;
create index if not exists idx_teacher_assignments_lookup on public.teacher_class_assignments (teacher_user_id, school_id, academic_year, is_active);
create index if not exists idx_attendance_student_date on public.attendance_records (student_id, attendance_date);
create index if not exists idx_sba_student on public.sba_records (student_id);
create index if not exists idx_welfare_student_time on public.welfare_logs (student_id, occurred_at desc);
create index if not exists idx_transactions_school_status on public.transactions (school_id, status);
create index if not exists idx_audit_entity on public.audit_logs (entity_name, entity_id, created_at desc);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger trg_schools_updated_at before update on public.schools
for each row execute function public.set_updated_at();
create trigger trg_users_updated_at before update on public.users
for each row execute function public.set_updated_at();
create trigger trg_admission_windows_updated_at before update on public.admission_windows
for each row execute function public.set_updated_at();
create trigger trg_students_updated_at before update on public.students
for each row execute function public.set_updated_at();
create trigger trg_teacher_assignments_updated_at before update on public.teacher_class_assignments
for each row execute function public.set_updated_at();
create trigger trg_attendance_updated_at before update on public.attendance_records
for each row execute function public.set_updated_at();
create trigger trg_sba_updated_at before update on public.sba_records
for each row execute function public.set_updated_at();
create trigger trg_welfare_updated_at before update on public.welfare_logs
for each row execute function public.set_updated_at();
create trigger trg_prospectus_updated_at before update on public.approved_prospectus_items
for each row execute function public.set_updated_at();
create trigger trg_voluntary_types_updated_at before update on public.voluntary_contribution_types
for each row execute function public.set_updated_at();
create trigger trg_transactions_updated_at before update on public.transactions
for each row execute function public.set_updated_at();

create or replace function public.log_audit()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_school_id uuid;
begin
  v_school_id := coalesce(new.school_id, old.school_id);

  insert into public.audit_logs (
    school_id,
    actor_user_id,
    action,
    entity_name,
    entity_id,
    previous_state_json,
    new_state_json,
    metadata_json
  )
  values (
    v_school_id,
    auth.uid(),
    tg_op,
    tg_table_name,
    coalesce(new.id, old.id),
    case when tg_op in ('UPDATE', 'DELETE') then to_jsonb(old) else null end,
    case when tg_op in ('INSERT', 'UPDATE') then to_jsonb(new) else null end,
    jsonb_build_object('table', tg_table_name)
  );

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$$;

create trigger trg_audit_users
after insert or update or delete on public.users
for each row execute function public.log_audit();

create trigger trg_audit_students
after insert or update or delete on public.students
for each row execute function public.log_audit();

create trigger trg_audit_parent_links
after insert or update or delete on public.parent_student_links
for each row execute function public.log_audit();

create trigger trg_audit_attendance
after insert or update or delete on public.attendance_records
for each row execute function public.log_audit();

create trigger trg_audit_sba
after insert or update or delete on public.sba_records
for each row execute function public.log_audit();

create trigger trg_audit_welfare
after insert or update or delete on public.welfare_logs
for each row execute function public.log_audit();

create trigger trg_audit_transactions
after insert or update or delete on public.transactions
for each row execute function public.log_audit();

create trigger trg_audit_prospectus
after insert or update or delete on public.approved_prospectus_items
for each row execute function public.log_audit();

create trigger trg_audit_voluntary_types
after insert or update or delete on public.voluntary_contribution_types
for each row execute function public.log_audit();

create or replace function public.validate_voluntary_transaction()
returns trigger
language plpgsql
as $$
declare
  v_status text;
begin
  select approval_status
    into v_status
  from public.voluntary_contribution_types
  where id = new.contribution_type_id;

  if v_status is distinct from 'approved' then
    raise exception 'Contribution type must be approved before transaction is allowed';
  end if;

  return new;
end;
$$;

create trigger trg_validate_voluntary_transaction
before insert or update on public.transactions
for each row execute function public.validate_voluntary_transaction();

create or replace function public.bootstrap_headmistress(
  p_school_name text,
  p_full_name text,
  p_phone text default null,
  p_email text default null,
  p_emis_code text default null,
  p_district text default null,
  p_region text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_school_id uuid;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  if exists (select 1 from public.users where id = auth.uid()) then
    raise exception 'User profile already exists';
  end if;

  insert into public.schools (name, emis_code, district, region)
  values (p_school_name, p_emis_code, p_district, p_region)
  returning id into v_school_id;

  insert into public.users (
    id,
    school_id,
    full_name,
    role,
    phone,
    email,
    is_active,
    is_verified,
    verified_at
  )
  values (
    auth.uid(),
    v_school_id,
    p_full_name,
    'headmistress',
    p_phone,
    p_email,
    true,
    true,
    now()
  );

  return v_school_id;
end;
$$;
