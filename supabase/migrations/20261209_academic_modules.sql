-- MA Miftahul Ulum Sucolor
-- Ekstensi modul akademik, buku induk, E-Rapor pendamping, dan peran operasional.
-- Jalankan SETELAH schema.sql lama pada project Supabase yang sudah berisi tabel awal.

alter type public.app_role add value if not exists 'operator';
alter type public.app_role add value if not exists 'waka_kurikulum';
alter type public.app_role add value if not exists 'wali_kelas';
alter type public.app_role add value if not exists 'guru_bk';
alter type public.app_role add value if not exists 'bendahara';
alter type public.app_role add value if not exists 'pustakawan';

create or replace function public.is_staff() returns boolean
language sql stable security definer set search_path=public
as $$ select coalesce((select role::text in ('admin','operator','kepala_madrasah','waka_kurikulum','guru','wali_kelas','guru_bk','bendahara','pustakawan') from public.profiles where id=auth.uid()),false) $$;

create or replace function public.is_academic_manager() returns boolean
language sql stable security definer set search_path=public
as $$ select coalesce((select role::text in ('admin','operator','kepala_madrasah','waka_kurikulum','wali_kelas') from public.profiles where id=auth.uid()),false) $$;

alter table public.school_settings add column if not exists rdm_url text;
alter table public.school_settings add column if not exists accreditation text;
alter table public.school_settings add column if not exists principal_name text;
alter table public.school_settings add column if not exists founded_year integer;

create table if not exists public.academic_terms (
 id uuid primary key default gen_random_uuid(), academic_year text not null,
 semester smallint not null check(semester in (1,2)), starts_on date, ends_on date,
 grade_entry_open boolean not null default false, is_active boolean not null default false,
 created_at timestamptz not null default now(), unique(academic_year,semester)
);

create table if not exists public.report_cards (
 id uuid primary key default gen_random_uuid(), student_id uuid not null references public.students(id) on delete cascade,
 class_id uuid references public.classes(id) on delete set null, academic_year text not null,
 semester smallint not null check(semester in (1,2)), status text not null default 'draft' check(status in ('draft','review','approved','published')),
 class_teacher_note text, attendance_summary text, extracurricular_summary text,
 prepared_by uuid references public.profiles(id) on delete set null,
 approved_by uuid references public.profiles(id) on delete set null,
 published_at timestamptz, created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 unique(student_id,academic_year,semester)
);

create table if not exists public.report_card_subjects (
 id uuid primary key default gen_random_uuid(), report_card_id uuid not null references public.report_cards(id) on delete cascade,
 subject_id uuid references public.subjects(id) on delete set null, subject_name text not null,
 knowledge_score numeric(5,2), skill_score numeric(5,2), final_score numeric(5,2),
 achievement_description text, teacher_note text, created_at timestamptz not null default now(),
 unique(report_card_id,subject_id)
);

create table if not exists public.student_book_entries (
 id uuid primary key default gen_random_uuid(), student_id uuid not null unique references public.students(id) on delete cascade,
 book_number text not null unique, admission_date date, last_education text, admission_notes text,
 identity_snapshot jsonb not null default '{}'::jsonb, guardian_snapshot jsonb not null default '{}'::jsonb,
 education_history jsonb not null default '[]'::jsonb, record_status text not null default 'aktif' check(record_status in ('aktif','lulus','pindah','keluar')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);

create table if not exists public.promotion_decisions (
 id uuid primary key default gen_random_uuid(), student_id uuid not null references public.students(id) on delete cascade,
 academic_year text not null, from_class_id uuid references public.classes(id) on delete set null,
 to_class_id uuid references public.classes(id) on delete set null,
 decision text not null check(decision in ('naik_kelas','tinggal_kelas','lulus','pindah')),
 notes text, decided_by uuid references public.profiles(id) on delete set null,
 created_at timestamptz not null default now(), unique(student_id,academic_year)
);

create table if not exists public.school_calendar_events (
 id uuid primary key default gen_random_uuid(), title text not null, description text,
 event_date date not null, event_time time, audience text default 'Semua warga madrasah',
 created_by uuid references public.profiles(id) on delete set null, created_at timestamptz not null default now()
);

create table if not exists public.parent_student_links (
 id uuid primary key default gen_random_uuid(), parent_user_id uuid not null references public.profiles(id) on delete cascade,
 student_id uuid not null references public.students(id) on delete cascade, relationship text default 'Orang Tua/Wali',
 created_at timestamptz not null default now(), unique(parent_user_id,student_id)
);

create table if not exists public.assessment_components (
 id uuid primary key default gen_random_uuid(), title text not null, assessment_type text not null default 'formatif',
 subject_id uuid references public.subjects(id) on delete set null, class_id uuid references public.classes(id) on delete cascade,
 teacher_id uuid references public.teachers(id) on delete set null, academic_year text not null,
 semester smallint not null check(semester in (1,2)), assessment_date date, max_score numeric(6,2) default 100,
 weight numeric(6,2) default 0, description text, created_at timestamptz not null default now()
);

create table if not exists public.assessment_scores (
 id uuid primary key default gen_random_uuid(), assessment_id uuid not null references public.assessment_components(id) on delete cascade,
 student_id uuid not null references public.students(id) on delete cascade, score numeric(6,2), feedback text,
 entered_by uuid references public.profiles(id) on delete set null, created_at timestamptz not null default now(),
 unique(assessment_id,student_id)
);

create table if not exists public.student_achievements (
 id uuid primary key default gen_random_uuid(), student_id uuid not null references public.students(id) on delete cascade,
 achievement_name text not null, category text, level text, organizer text, achievement_date date, certificate_url text,
 notes text, created_at timestamptz not null default now()
);

alter table public.academic_terms enable row level security;
alter table public.report_cards enable row level security;
alter table public.report_card_subjects enable row level security;
alter table public.student_book_entries enable row level security;
alter table public.promotion_decisions enable row level security;
alter table public.school_calendar_events enable row level security;
alter table public.parent_student_links enable row level security;
alter table public.assessment_components enable row level security;
alter table public.assessment_scores enable row level security;
alter table public.student_achievements enable row level security;

-- Policies are dropped/recreated to make this migration safe to re-run.
drop policy if exists "terms read authenticated" on public.academic_terms;
drop policy if exists "terms staff manage" on public.academic_terms;
create policy "terms read authenticated" on public.academic_terms for select using (auth.uid() is not null);
create policy "terms staff manage" on public.academic_terms for all using (public.is_academic_manager()) with check (public.is_academic_manager());

drop policy if exists "report cards own or staff read" on public.report_cards;
drop policy if exists "report cards staff manage" on public.report_cards;
create policy "report cards own or staff read" on public.report_cards for select using (
 public.is_staff() or exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid() and report_cards.status='published')
 or exists(select 1 from public.parent_student_links p where p.student_id=report_cards.student_id and p.parent_user_id=auth.uid() and report_cards.status='published')
);
create policy "report cards staff manage" on public.report_cards for all using (public.is_academic_manager()) with check (public.is_academic_manager());

drop policy if exists "report card subjects authorized read" on public.report_card_subjects;
drop policy if exists "report card subjects staff manage" on public.report_card_subjects;
drop policy if exists "teacher maintain report card subjects" on public.report_card_subjects;
create policy "report card subjects authorized read" on public.report_card_subjects for select using (
 public.is_staff() or exists(select 1 from public.report_cards r join public.students s on s.id=r.student_id where r.id=report_card_id and s.user_id=auth.uid() and r.status='published')
 or exists(select 1 from public.report_cards r join public.parent_student_links p on p.student_id=r.student_id where r.id=report_card_id and p.parent_user_id=auth.uid() and r.status='published')
);
create policy "report card subjects staff manage" on public.report_card_subjects for all using (coalesce((select role::text in ('admin','operator','kepala_madrasah','waka_kurikulum','guru','wali_kelas') from public.profiles where id=auth.uid()),false)) with check (coalesce((select role::text in ('admin','operator','kepala_madrasah','waka_kurikulum','guru','wali_kelas') from public.profiles where id=auth.uid()),false));

drop policy if exists "book entries student or parent read" on public.student_book_entries;
drop policy if exists "book entries staff manage" on public.student_book_entries;
create policy "book entries student or parent read" on public.student_book_entries for select using (
 public.is_staff() or exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid())
 or exists(select 1 from public.parent_student_links p where p.student_id=student_book_entries.student_id and p.parent_user_id=auth.uid())
);
create policy "book entries staff manage" on public.student_book_entries for all using (public.is_academic_manager()) with check (public.is_academic_manager());

drop policy if exists "promotion staff read" on public.promotion_decisions;
drop policy if exists "promotion manager manage" on public.promotion_decisions;
create policy "promotion staff read" on public.promotion_decisions for select using (public.is_staff());
create policy "promotion manager manage" on public.promotion_decisions for all using (public.is_academic_manager()) with check (public.is_academic_manager());

drop policy if exists "calendar public read" on public.school_calendar_events;
drop policy if exists "calendar staff manage" on public.school_calendar_events;
create policy "calendar public read" on public.school_calendar_events for select using (true);
create policy "calendar staff manage" on public.school_calendar_events for all using (public.is_staff()) with check (public.is_staff());

drop policy if exists "parent links own read" on public.parent_student_links;
drop policy if exists "parent links manager manage" on public.parent_student_links;
create policy "parent links own read" on public.parent_student_links for select using (parent_user_id=auth.uid() or public.is_academic_manager());
create policy "parent links manager manage" on public.parent_student_links for all using (public.is_academic_manager()) with check (public.is_academic_manager());

drop policy if exists "assessment components read authorized" on public.assessment_components;
drop policy if exists "assessment components staff manage" on public.assessment_components;
create policy "assessment components read authorized" on public.assessment_components for select using (auth.uid() is not null);
create policy "assessment components staff manage" on public.assessment_components for all using (public.is_staff()) with check (public.is_staff());

drop policy if exists "assessment scores own or staff read" on public.assessment_scores;
drop policy if exists "assessment scores staff manage" on public.assessment_scores;
create policy "assessment scores own or staff read" on public.assessment_scores for select using (
 public.is_staff() or exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid())
 or exists(select 1 from public.parent_student_links p where p.student_id=assessment_scores.student_id and p.parent_user_id=auth.uid())
);
create policy "assessment scores staff manage" on public.assessment_scores for all using (public.is_staff()) with check (public.is_staff());

drop policy if exists "achievements own or staff read" on public.student_achievements;
drop policy if exists "achievements staff manage" on public.student_achievements;
create policy "achievements own or staff read" on public.student_achievements for select using (
 public.is_staff() or exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid())
 or exists(select 1 from public.parent_student_links p where p.student_id=student_achievements.student_id and p.parent_user_id=auth.uid())
);
create policy "achievements staff manage" on public.student_achievements for all using (public.is_staff()) with check (public.is_staff());

-- No RDM credentials are stored in this database. Keep the RDM service login separate.

-- Parent access is granted only through an explicit parent_student_links record.
drop policy if exists "students read linked parent" on public.students;
create policy "students read linked parent" on public.students for select using (
 exists(select 1 from public.parent_student_links p where p.student_id=students.id and p.parent_user_id=auth.uid())
);
drop policy if exists "attendance linked parent read" on public.attendance;
create policy "attendance linked parent read" on public.attendance for select using (
 exists(select 1 from public.parent_student_links p where p.student_id=attendance.student_id and p.parent_user_id=auth.uid())
);
drop policy if exists "grades linked parent read" on public.grades;
create policy "grades linked parent read" on public.grades for select using (
 exists(select 1 from public.parent_student_links p where p.student_id=grades.student_id and p.parent_user_id=auth.uid())
);
drop policy if exists "invoices linked parent read" on public.fee_invoices;
create policy "invoices linked parent read" on public.fee_invoices for select using (
 exists(select 1 from public.parent_student_links p where p.student_id=fee_invoices.student_id and p.parent_user_id=auth.uid())
);

-- Ensure management roles can maintain core master data on an upgraded installation.
drop policy if exists "operator manage students" on public.students;
create policy "operator manage students" on public.students for all using (public.is_academic_manager()) with check (public.is_academic_manager());
drop policy if exists "operator manage teachers" on public.teachers;
create policy "operator manage teachers" on public.teachers for all using (public.is_academic_manager()) with check (public.is_academic_manager());
drop policy if exists "operator manage classes" on public.classes;
create policy "operator manage classes" on public.classes for all using (public.is_academic_manager()) with check (public.is_academic_manager());


create or replace function public.populate_student_book_snapshot() returns trigger
language plpgsql security definer set search_path=public as $$
declare s public.students%rowtype;
begin
  select * into s from public.students where id=new.student_id;
  if found then
    if new.identity_snapshot='{}'::jsonb then
      new.identity_snapshot := jsonb_build_object('nis',s.nis,'nisn',s.nisn,'full_name',s.full_name,'gender',s.gender,'birth_place',s.birth_place,'birth_date',s.birth_date,'address',s.address,'enrollment_year',s.enrollment_year);
    end if;
    if new.guardian_snapshot='{}'::jsonb then
      new.guardian_snapshot := jsonb_build_object('parent_name',s.parent_name,'parent_phone',s.parent_phone);
    end if;
  end if;
  return new;
end;
$$;
drop trigger if exists student_book_snapshot_before_write on public.student_book_entries;
create trigger student_book_snapshot_before_write before insert or update on public.student_book_entries
for each row execute function public.populate_student_book_snapshot();

drop policy if exists "finance officer manage invoices" on public.fee_invoices;
create policy "finance officer manage invoices" on public.fee_invoices for all
using (coalesce((select role::text in ('admin','kepala_madrasah','bendahara') from public.profiles where id=auth.uid()),false))
with check (coalesce((select role::text in ('admin','kepala_madrasah','bendahara') from public.profiles where id=auth.uid()),false));
