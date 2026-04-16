-- PSTS Phase 1 RLS and policy layer
-- Apply after 0001_initial_schema.sql

alter table public.schools enable row level security;
alter table public.users enable row level security;
alter table public.admission_windows enable row level security;
alter table public.students enable row level security;
alter table public.parent_student_links enable row level security;
alter table public.teacher_class_assignments enable row level security;
alter table public.parent_invites enable row level security;
alter table public.attendance_records enable row level security;
alter table public.sba_records enable row level security;
alter table public.welfare_logs enable row level security;
alter table public.voice_notes enable row level security;
alter table public.approved_prospectus_items enable row level security;
alter table public.voluntary_contribution_types enable row level security;
alter table public.transactions enable row level security;
alter table public.audit_logs enable row level security;

create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select u.role from public.users u where u.id = auth.uid() and u.is_active = true;
$$;

create or replace function public.current_user_school_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select u.school_id from public.users u where u.id = auth.uid() and u.is_active = true;
$$;

create or replace function public.is_headmistress()
returns boolean
language sql
stable
as $$
  select public.current_user_role() = 'headmistress';
$$;

create or replace function public.is_academic_admin()
returns boolean
language sql
stable
as $$
  select public.current_user_role() = 'academic_admin';
$$;

create or replace function public.is_finance_admin()
returns boolean
language sql
stable
as $$
  select public.current_user_role() = 'finance_admin';
$$;

create or replace function public.is_welfare_admin()
returns boolean
language sql
stable
as $$
  select public.current_user_role() = 'welfare_admin';
$$;

create or replace function public.is_teacher()
returns boolean
language sql
stable
as $$
  select public.current_user_role() = 'teacher';
$$;

create or replace function public.is_parent()
returns boolean
language sql
stable
as $$
  select public.current_user_role() = 'parent';
$$;

create or replace function public.can_view_student(p_student_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.students s
    where s.id = p_student_id
      and s.school_id = public.current_user_school_id()
      and (
        public.is_headmistress()
        or public.is_academic_admin()
        or public.is_welfare_admin()
        or (
          public.is_teacher()
          and exists (
            select 1
            from public.teacher_class_assignments tca
            where tca.teacher_user_id = auth.uid()
              and tca.school_id = s.school_id
              and tca.is_active = true
              and (tca.form_level = s.form_level or tca.class_label = s.form_level)
          )
        )
        or (
          public.is_parent()
          and exists (
            select 1
            from public.parent_student_links psl
            where psl.parent_user_id = auth.uid()
              and psl.student_id = s.id
              and psl.is_active = true
          )
        )
      )
  );
$$;

create or replace function public.can_form_master_create_student(p_form_level text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.teacher_class_assignments tca
    join public.admission_windows aw on aw.school_id = tca.school_id
    where tca.teacher_user_id = auth.uid()
      and tca.is_form_master = true
      and tca.is_active = true
      and tca.form_level = p_form_level
      and aw.is_open = true
      and current_date between aw.starts_on and aw.ends_on
      and tca.school_id = public.current_user_school_id()
  );
$$;

drop policy if exists schools_select_policy on public.schools;
create policy schools_select_policy
on public.schools
for select
using (id = public.current_user_school_id());

drop policy if exists users_select_policy on public.users;
create policy users_select_policy
on public.users
for select
using (
  school_id = public.current_user_school_id()
  and (
    id = auth.uid()
    or public.is_headmistress()
    or public.is_academic_admin()
    or public.is_finance_admin()
    or public.is_welfare_admin()
  )
);

drop policy if exists users_insert_policy on public.users;
create policy users_insert_policy
on public.users
for insert
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or public.is_finance_admin()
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

drop policy if exists admission_windows_select_policy on public.admission_windows;
create policy admission_windows_select_policy
on public.admission_windows
for select
using (school_id = public.current_user_school_id());

drop policy if exists admission_windows_write_policy on public.admission_windows;
create policy admission_windows_write_policy
on public.admission_windows
for all
using (school_id = public.current_user_school_id() and public.is_headmistress())
with check (school_id = public.current_user_school_id() and public.is_headmistress());

drop policy if exists students_select_policy on public.students;
create policy students_select_policy
on public.students
for select
using (public.can_view_student(id));

drop policy if exists students_insert_policy on public.students;
create policy students_insert_policy
on public.students
for insert
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or (public.is_teacher() and public.can_form_master_create_student(form_level))
  )
);

drop policy if exists students_update_policy on public.students;
create policy students_update_policy
on public.students
for update
using (
  school_id = public.current_user_school_id()
  and (public.is_headmistress() or public.is_academic_admin())
)
with check (
  school_id = public.current_user_school_id()
  and (public.is_headmistress() or public.is_academic_admin())
);

drop policy if exists parent_links_select_policy on public.parent_student_links;
create policy parent_links_select_policy
on public.parent_student_links
for select
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or parent_user_id = auth.uid()
  )
);

drop policy if exists parent_links_write_policy on public.parent_student_links;
create policy parent_links_write_policy
on public.parent_student_links
for all
using (
  school_id = public.current_user_school_id()
  and (public.is_headmistress() or public.is_academic_admin())
)
with check (
  school_id = public.current_user_school_id()
  and (public.is_headmistress() or public.is_academic_admin())
);

drop policy if exists assignments_select_policy on public.teacher_class_assignments;
create policy assignments_select_policy
on public.teacher_class_assignments
for select
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or teacher_user_id = auth.uid()
  )
);

drop policy if exists assignments_write_policy on public.teacher_class_assignments;
create policy assignments_write_policy
on public.teacher_class_assignments
for all
using (
  school_id = public.current_user_school_id()
  and (public.is_headmistress() or public.is_academic_admin())
)
with check (
  school_id = public.current_user_school_id()
  and (public.is_headmistress() or public.is_academic_admin())
);

drop policy if exists parent_invites_select_policy on public.parent_invites;
create policy parent_invites_select_policy
on public.parent_invites
for select
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or public.is_teacher()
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
    or public.is_teacher()
  )
);

drop policy if exists attendance_select_policy on public.attendance_records;
create policy attendance_select_policy
on public.attendance_records
for select
using (public.can_view_student(student_id));

drop policy if exists attendance_write_policy on public.attendance_records;
create policy attendance_write_policy
on public.attendance_records
for insert
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or (
      public.is_teacher()
      and marked_by_user_id = auth.uid()
      and exists (
        select 1
        from public.teacher_class_assignments tca
        where tca.teacher_user_id = auth.uid()
          and tca.school_id = attendance_records.school_id
          and tca.class_label = attendance_records.class_label
          and tca.is_active = true
      )
    )
  )
);

drop policy if exists attendance_update_policy on public.attendance_records;
create policy attendance_update_policy
on public.attendance_records
for update
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or marked_by_user_id = auth.uid()
  )
)
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or marked_by_user_id = auth.uid()
  )
);

drop policy if exists sba_select_policy on public.sba_records;
create policy sba_select_policy
on public.sba_records
for select
using (public.can_view_student(student_id));

drop policy if exists sba_write_policy on public.sba_records;
create policy sba_write_policy
on public.sba_records
for insert
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or (public.is_teacher() and entered_by_user_id = auth.uid())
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
    or entered_by_user_id = auth.uid()
  )
)
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or entered_by_user_id = auth.uid()
  )
);

drop policy if exists welfare_select_policy on public.welfare_logs;
create policy welfare_select_policy
on public.welfare_logs
for select
using (public.can_view_student(student_id));

drop policy if exists welfare_write_policy on public.welfare_logs;
create policy welfare_write_policy
on public.welfare_logs
for insert
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_welfare_admin()
    or public.is_teacher()
  )
  and recorded_by_user_id = auth.uid()
);

drop policy if exists welfare_update_policy on public.welfare_logs;
create policy welfare_update_policy
on public.welfare_logs
for update
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_welfare_admin()
    or recorded_by_user_id = auth.uid()
  )
)
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_welfare_admin()
    or recorded_by_user_id = auth.uid()
  )
);

drop policy if exists voice_notes_select_policy on public.voice_notes;
create policy voice_notes_select_policy
on public.voice_notes
for select
using (public.can_view_student(student_id));

drop policy if exists voice_notes_write_policy on public.voice_notes;
create policy voice_notes_write_policy
on public.voice_notes
for insert
with check (
  school_id = public.current_user_school_id()
  and uploaded_by_user_id = auth.uid()
  and (
    public.is_headmistress()
    or public.is_welfare_admin()
    or public.is_teacher()
  )
);

drop policy if exists prospectus_select_policy on public.approved_prospectus_items;
create policy prospectus_select_policy
on public.approved_prospectus_items
for select
using (school_id = public.current_user_school_id());

drop policy if exists prospectus_insert_policy on public.approved_prospectus_items;
create policy prospectus_insert_policy
on public.approved_prospectus_items
for insert
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_finance_admin()
  )
);

drop policy if exists prospectus_update_policy on public.approved_prospectus_items;
create policy prospectus_update_policy
on public.approved_prospectus_items
for update
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_finance_admin()
  )
)
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_finance_admin()
  )
);

drop policy if exists voluntary_types_select_policy on public.voluntary_contribution_types;
create policy voluntary_types_select_policy
on public.voluntary_contribution_types
for select
using (school_id = public.current_user_school_id());

drop policy if exists voluntary_types_insert_policy on public.voluntary_contribution_types;
create policy voluntary_types_insert_policy
on public.voluntary_contribution_types
for insert
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_finance_admin()
  )
);

drop policy if exists voluntary_types_update_policy on public.voluntary_contribution_types;
create policy voluntary_types_update_policy
on public.voluntary_contribution_types
for update
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_finance_admin()
  )
)
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_finance_admin()
  )
);

drop policy if exists transactions_select_policy on public.transactions;
create policy transactions_select_policy
on public.transactions
for select
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_finance_admin()
    or (
      public.is_parent()
      and exists (
        select 1
        from public.parent_student_links psl
        where psl.parent_user_id = auth.uid()
          and psl.student_id = transactions.student_id
          and psl.is_active = true
      )
    )
  )
);

drop policy if exists transactions_insert_policy on public.transactions;
create policy transactions_insert_policy
on public.transactions
for insert
with check (
  school_id = public.current_user_school_id()
  and initiated_by_user_id = auth.uid()
  and (
    public.is_headmistress()
    or public.is_finance_admin()
    or (
      public.is_parent()
      and exists (
        select 1
        from public.parent_student_links psl
        where psl.parent_user_id = auth.uid()
          and psl.student_id = transactions.student_id
          and psl.is_active = true
      )
    )
  )
);

drop policy if exists transactions_update_policy on public.transactions;
create policy transactions_update_policy
on public.transactions
for update
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_finance_admin()
  )
)
with check (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_finance_admin()
  )
);

drop policy if exists audit_select_policy on public.audit_logs;
create policy audit_select_policy
on public.audit_logs
for select
using (
  school_id = public.current_user_school_id()
  and (
    public.is_headmistress()
    or public.is_academic_admin()
    or public.is_finance_admin()
    or public.is_welfare_admin()
  )
);

revoke all on function public.current_user_role() from public;
revoke all on function public.current_user_school_id() from public;
revoke all on function public.can_view_student(uuid) from public;
revoke all on function public.can_form_master_create_student(text) from public;

grant execute on function public.current_user_role() to authenticated;
grant execute on function public.current_user_school_id() to authenticated;
grant execute on function public.can_view_student(uuid) to authenticated;
grant execute on function public.can_form_master_create_student(text) to authenticated;
grant execute on function public.bootstrap_headmistress(text, text, text, text, text, text, text) to authenticated;
