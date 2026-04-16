# Data Model

## Core Design Rules

- every table must include created_at and updated_at where records can change
- every user-facing entity should be tied to school_id
- approval-sensitive and money-related tables must include audit-friendly metadata
- parent access should resolve through student-parent linkage, not broad school visibility
- migration SQL files under `supabase/migrations` are the canonical schema source

## Core Entities

### users

- id: uuid primary key
- school_id: uuid not null
- full_name: text not null
- role: text constrained to supported roles
- phone: text unique where possible
- email: text optional
- is_active: boolean default true
- created_at: timestamptz default now()
- updated_at: timestamptz default now()

### students

- id: uuid primary key
- school_id: uuid not null
- admission_no: text optional unique per school
- full_name: text not null
- form_level: text not null
- programme: text optional
- house: text optional
- is_boarder: boolean default false
- status: text default active
- created_at: timestamptz default now()
- updated_at: timestamptz default now()

### parent_student_links

- id: uuid primary key
- school_id: uuid not null
- parent_user_id: uuid references users(id)
- student_id: uuid references students(id)
- relationship: text
- is_primary_contact: boolean default false
- created_at: timestamptz default now()

### teacher_class_assignments

- id: uuid primary key
- school_id: uuid not null
- teacher_user_id: uuid references users(id)
- class_label: text not null
- subject_name: text optional
- academic_year: text not null

### attendance_records

- id: uuid primary key
- school_id: uuid not null
- student_id: uuid references students(id)
- class_label: text not null
- marked_by_user_id: uuid references users(id)
- attendance_date: date not null
- status: text check in ('present', 'absent', 'late', 'excused')
- comment: text optional
- sync_source: text default 'mobile'
- created_at: timestamptz default now()

### sba_records

- id: uuid primary key
- school_id: uuid not null
- student_id: uuid references students(id)
- subject_name: text not null
- term_name: text not null
- score: numeric(5,2)
- comment: text
- entered_by_user_id: uuid references users(id)
- created_at: timestamptz default now()
- updated_at: timestamptz default now()

### welfare_logs

- id: uuid primary key
- school_id: uuid not null
- student_id: uuid references students(id)
- log_type: text check in ('dorm', 'feeding', 'health', 'chaplain', 'concern')
- severity: text check in ('info', 'warning', 'urgent')
- title: text not null
- details: text
- recorded_by_user_id: uuid references users(id)
- requires_parent_alert: boolean default false
- occurred_at: timestamptz not null
- created_at: timestamptz default now()

### voice_notes

- id: uuid primary key
- school_id: uuid not null
- student_id: uuid references students(id)
- welfare_log_id: uuid references welfare_logs(id)
- storage_path: text not null
- language_code: text default 'tw-GH'
- uploaded_by_user_id: uuid references users(id)
- created_at: timestamptz default now()

### approved_prospectus_items

- id: uuid primary key
- school_id: uuid not null
- item_name: text not null
- category: text not null
- item_type: text check in ('compulsory', 'optional')
- source_year: text not null
- is_approved: boolean default true
- approved_by_user_id: uuid references users(id)
- approved_at: timestamptz
- created_at: timestamptz default now()

### voluntary_contribution_types

- id: uuid primary key
- school_id: uuid not null
- title: text not null
- description: text
- approval_status: text check in ('draft', 'approved', 'disabled')
- approved_by_user_id: uuid references users(id)
- approved_at: timestamptz
- created_at: timestamptz default now()

### transactions

- id: uuid primary key
- school_id: uuid not null
- student_id: uuid references students(id)
- contribution_type_id: uuid references voluntary_contribution_types(id)
- amount: numeric(12,2) not null
- currency_code: text default 'GHS'
- payment_channel: text
- external_reference: text
- receipt_url: text
- status: text check in ('pending', 'paid', 'failed', 'reversed')
- initiated_by_user_id: uuid references users(id)
- created_at: timestamptz default now()

### audit_logs

- id: uuid primary key
- school_id: uuid not null
- actor_user_id: uuid references users(id)
- action: text not null
- entity_name: text not null
- entity_id: uuid
- metadata_json: jsonb default '{}'::jsonb
- created_at: timestamptz default now()

## Starter SQL

Canonical SQL lives in:

- `supabase/migrations/0001_initial_schema.sql`
- `supabase/migrations/0002_rls_and_policies.sql`
- `supabase/migrations/0003_security_hardening.sql`

Use these migration files as the single source of truth for implementation and testing.

## RLS Intent

- parents read students only through parent_student_links
- teachers insert and update only for assigned classes
- finance admin cannot see unrelated welfare notes
- welfare admin cannot manage academic scores outside approved summaries
- headmistress can read all school records
- pending unverified staff must not receive privileged role resolution
- teachers must be class-assignment scoped for both attendance and SBA writes
