-- MA Miftahul Ulum Sucolor | Supabase schema
-- Jalankan di Supabase SQL Editor pada project BARU/yang memang disiapkan untuk website ini.
create extension if not exists pgcrypto;

create type public.app_role as enum ('admin','operator','kepala_madrasah','waka_kurikulum','guru','wali_kelas','guru_bk','bendahara','pustakawan','siswa','orang_tua');
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '', email text unique,
 role public.app_role not null default 'siswa', phone text, avatar_url text,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.school_settings (id uuid primary key default gen_random_uuid(), school_name text not null default 'Madrasah Aliyah Miftahul Ulum Sucolor', npsn text, address text, village text default 'Sucolor', district text, regency text, province text default 'Jawa Timur', phone text, email text, website text, logo_url text, academic_year text default '2026/2027', vision text, mission text, updated_at timestamptz default now());
create table public.students (id uuid primary key default gen_random_uuid(), user_id uuid unique references public.profiles(id) on delete set null, nis text unique not null, nisn text unique, full_name text not null, gender text check(gender in ('L','P')), birth_place text, birth_date date, address text, phone text, parent_name text, parent_phone text, class_id uuid, enrollment_year int, status text not null default 'aktif', created_at timestamptz default now());
create table public.teachers (id uuid primary key default gen_random_uuid(), user_id uuid unique references public.profiles(id) on delete set null, nip text unique, full_name text not null, email text, phone text, subject_specialty text, employment_status text default 'aktif', created_at timestamptz default now());
create table public.classes (id uuid primary key default gen_random_uuid(), name text not null, grade_level int not null check(grade_level between 10 and 12), academic_year text not null default '2026/2027', homeroom_teacher_id uuid references public.teachers(id) on delete set null, capacity int default 36, created_at timestamptz default now(), unique(name,academic_year));
alter table public.students add constraint students_class_fk foreign key(class_id) references public.classes(id) on delete set null;
create table public.subjects (id uuid primary key default gen_random_uuid(), code text unique, name text not null, weekly_hours int default 2, grade_level int[], created_at timestamptz default now());
create table public.class_schedules (id uuid primary key default gen_random_uuid(), class_id uuid references public.classes(id) on delete cascade, subject_id uuid references public.subjects(id) on delete cascade, teacher_id uuid references public.teachers(id) on delete set null, day_of_week smallint not null check(day_of_week between 1 and 6), start_time time not null, end_time time not null, room text, academic_year text default '2026/2027');
create table public.attendance (id uuid primary key default gen_random_uuid(), student_id uuid references public.students(id) on delete cascade, teacher_id uuid references public.teachers(id) on delete set null, class_id uuid references public.classes(id) on delete set null, attendance_date date not null default current_date, status text not null check(status in ('hadir','izin','sakit','alpa','terlambat')), notes text, recorded_by uuid references public.profiles(id), created_at timestamptz default now(), unique(student_id,attendance_date));
create table public.teaching_journals (id uuid primary key default gen_random_uuid(), teacher_id uuid references public.teachers(id) on delete cascade, class_id uuid references public.classes(id) on delete set null, subject_id uuid references public.subjects(id) on delete set null, journal_date date not null default current_date, topic text not null, learning_activity text, reflection text, created_at timestamptz default now());
create table public.learning_materials (id uuid primary key default gen_random_uuid(), teacher_id uuid references public.teachers(id) on delete set null, class_id uuid references public.classes(id) on delete cascade, subject_id uuid references public.subjects(id) on delete set null, title text not null, description text, file_url text, published boolean default false, due_date timestamptz, created_at timestamptz default now());
create table public.assignments (id uuid primary key default gen_random_uuid(), material_id uuid references public.learning_materials(id) on delete cascade, title text not null, instructions text, due_at timestamptz, max_score numeric(5,2) default 100, created_at timestamptz default now());
create table public.assignment_submissions (id uuid primary key default gen_random_uuid(), assignment_id uuid references public.assignments(id) on delete cascade, student_id uuid references public.students(id) on delete cascade, answer_text text, file_url text, submitted_at timestamptz default now(), score numeric(5,2), feedback text, graded_by uuid references public.profiles(id), unique(assignment_id,student_id));
create table public.exams (id uuid primary key default gen_random_uuid(), title text not null, subject_id uuid references public.subjects(id) on delete set null, class_id uuid references public.classes(id) on delete cascade, teacher_id uuid references public.teachers(id) on delete set null, starts_at timestamptz, ends_at timestamptz, duration_minutes int, instructions text, published boolean default false, created_at timestamptz default now());
create table public.exam_questions (id uuid primary key default gen_random_uuid(), exam_id uuid references public.exams(id) on delete cascade, question_text text not null, question_type text not null default 'multiple_choice', options jsonb, correct_answer text, points numeric(5,2) default 1, position int default 0);
create table public.exam_attempts (id uuid primary key default gen_random_uuid(), exam_id uuid references public.exams(id) on delete cascade, student_id uuid references public.students(id) on delete cascade, answers jsonb default '{}', score numeric(5,2), started_at timestamptz default now(), submitted_at timestamptz, unique(exam_id,student_id));
create table public.grades (id uuid primary key default gen_random_uuid(), student_id uuid references public.students(id) on delete cascade, subject_id uuid references public.subjects(id) on delete cascade, teacher_id uuid references public.teachers(id) on delete set null, academic_year text default '2026/2027', semester smallint check(semester in (1,2)), knowledge_score numeric(5,2), skill_score numeric(5,2), attitude text, notes text, created_at timestamptz default now(), unique(student_id,subject_id,academic_year,semester));
create table public.fee_invoices (id uuid primary key default gen_random_uuid(), student_id uuid references public.students(id) on delete cascade, invoice_number text unique not null, description text not null, amount numeric(12,2) not null, due_date date, status text not null default 'belum_bayar' check(status in ('belum_bayar','menunggu_verifikasi','lunas','dibatalkan')), proof_url text, verified_by uuid references public.profiles(id), paid_at timestamptz, created_at timestamptz default now());
create table public.library_books (id uuid primary key default gen_random_uuid(), isbn text, title text not null, author text, publisher text, publication_year int, stock int default 0, cover_url text, created_at timestamptz default now());
create table public.library_loans (id uuid primary key default gen_random_uuid(), book_id uuid references public.library_books(id) on delete cascade, student_id uuid references public.students(id) on delete cascade, borrowed_at date default current_date, due_at date, returned_at date, status text default 'dipinjam');
create table public.announcements (id uuid primary key default gen_random_uuid(), title text not null, body text not null, audience text[] default array['semua'], published boolean default false, published_at timestamptz, author_id uuid references public.profiles(id), created_at timestamptz default now());
create table public.posts (id uuid primary key default gen_random_uuid(), title text not null, slug text unique, excerpt text, body text, cover_url text, category text, published boolean default false, published_at timestamptz, author_id uuid references public.profiles(id), created_at timestamptz default now());
create table public.gallery_items (id uuid primary key default gen_random_uuid(), title text not null, description text, media_url text not null, media_type text default 'image', event_date date, published boolean default true, created_at timestamptz default now());
create table public.ppdb_applications (id uuid primary key default gen_random_uuid(), registration_number text unique not null, applicant_name text not null, gender text, birth_place text, birth_date date, previous_school text, parent_name text, parent_phone text, address text, documents jsonb default '{}', status text default 'menunggu_verifikasi', notes text, created_at timestamptz default now());
create table public.messages (id uuid primary key default gen_random_uuid(), sender_id uuid references public.profiles(id) on delete cascade, recipient_id uuid references public.profiles(id) on delete cascade, subject text, body text not null, read_at timestamptz, created_at timestamptz default now());
create table public.activity_logs (id uuid primary key default gen_random_uuid(), actor_id uuid references public.profiles(id) on delete set null, action text not null, entity text, entity_id uuid, details jsonb, created_at timestamptz default now());

create or replace function public.current_app_role() returns public.app_role language sql stable security definer set search_path=public as $$ select role from public.profiles where id=auth.uid() $$;
create or replace function public.is_staff() returns boolean language sql stable security definer set search_path=public as $$ select coalesce(public.current_app_role() in ('admin','kepala_madrasah','guru'),false) $$;
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$ begin insert into public.profiles(id,full_name,email,role) values(new.id,coalesce(new.raw_user_meta_data->>'full_name',''),new.email,'siswa'); return new; end; $$;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

-- Enable RLS on all application tables.
do $$ declare t text; begin foreach t in array array['profiles','school_settings','students','teachers','classes','subjects','class_schedules','attendance','teaching_journals','learning_materials','assignments','assignment_submissions','exams','exam_questions','exam_attempts','grades','fee_invoices','library_books','library_loans','announcements','posts','gallery_items','ppdb_applications','messages','activity_logs'] loop execute format('alter table public.%I enable row level security',t); end loop; end $$;

-- Profiles: users can read their own profile; admins manage all profiles.
create policy "profile read self or admin" on public.profiles for select using (id=auth.uid() or public.current_app_role()='admin');
create policy "profile update self or admin" on public.profiles for update using (id=auth.uid() or public.current_app_role()='admin') with check (id=auth.uid() or public.current_app_role()='admin');
-- Prevent users from promoting their own account by editing the profile role.
create or replace function public.prevent_profile_role_escalation() returns trigger
language plpgsql security definer set search_path=public as $$
begin
  if auth.uid() = old.id and coalesce(public.current_app_role() <> 'admin', true) and new.role is distinct from old.role then
    raise exception 'Perubahan role hanya dapat dilakukan administrator.';
  end if;
  return new;
end;
$$;
drop trigger if exists protect_profile_role on public.profiles;
create trigger protect_profile_role before update on public.profiles
for each row execute function public.prevent_profile_role_escalation();
-- Publicly readable published school content.
create policy "school settings read" on public.school_settings for select using (true);
create policy "school settings admin" on public.school_settings for all using (public.current_app_role()='admin') with check (public.current_app_role()='admin');
create policy "public announcements read" on public.announcements for select using (published=true);
create policy "staff announcements manage" on public.announcements for all using (public.is_staff()) with check (public.is_staff());
create policy "public posts read" on public.posts for select using (published=true or public.is_staff());
create policy "staff posts manage" on public.posts for all using (public.is_staff()) with check (public.is_staff());
create policy "public gallery read" on public.gallery_items for select using (published=true or public.is_staff());
create policy "staff gallery manage" on public.gallery_items for all using (public.is_staff()) with check (public.is_staff());
create policy "public ppdb submit" on public.ppdb_applications for insert with check (true);
create policy "staff ppdb manage" on public.ppdb_applications for all using (public.is_staff()) with check (public.is_staff());
-- Staff data access. Student-specific policies are refined by user_id ownership.
create policy "students read self or staff" on public.students for select using (user_id=auth.uid() or public.is_staff());
create policy "admin manage students" on public.students for all using (public.current_app_role() in ('admin','kepala_madrasah')) with check (public.current_app_role() in ('admin','kepala_madrasah'));
create policy "teachers read authenticated" on public.teachers for select using (auth.uid() is not null);
create policy "admin manage teachers" on public.teachers for all using (public.current_app_role() in ('admin','kepala_madrasah')) with check (public.current_app_role() in ('admin','kepala_madrasah'));
create policy "classes read authenticated" on public.classes for select using (auth.uid() is not null);
create policy "staff manage classes" on public.classes for all using (public.current_app_role() in ('admin','kepala_madrasah')) with check (public.current_app_role() in ('admin','kepala_madrasah'));
create policy "subjects read authenticated" on public.subjects for select using (auth.uid() is not null);
create policy "staff manage subjects" on public.subjects for all using (public.is_staff()) with check (public.is_staff());
create policy "schedules read authenticated" on public.class_schedules for select using (auth.uid() is not null);
create policy "staff manage schedules" on public.class_schedules for all using (public.is_staff()) with check (public.is_staff());
create policy "attendance read authorized" on public.attendance for select using (public.is_staff() or exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()));
create policy "staff manage attendance" on public.attendance for all using (public.is_staff()) with check (public.is_staff());
create policy "journals staff" on public.teaching_journals for all using (public.is_staff()) with check (public.is_staff());
create policy "materials read published" on public.learning_materials for select using (published=true or public.is_staff());
create policy "staff manage materials" on public.learning_materials for all using (public.is_staff()) with check (public.is_staff());
create policy "assignments read" on public.assignments for select using (public.is_staff() or exists(select 1 from public.learning_materials m where m.id=material_id and m.published=true));
create policy "staff manage assignments" on public.assignments for all using (public.is_staff()) with check (public.is_staff());
create policy "submissions student or staff read" on public.assignment_submissions for select using (public.is_staff() or exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()));
create policy "student submit own" on public.assignment_submissions for insert with check (exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()));
create policy "staff grade submissions" on public.assignment_submissions for update using (public.is_staff()) with check (public.is_staff());
create policy "exams read published" on public.exams for select using (published=true or public.is_staff());
create policy "staff manage exams" on public.exams for all using (public.is_staff()) with check (public.is_staff());
create policy "exam questions staff" on public.exam_questions for all using (public.is_staff()) with check (public.is_staff());
create policy "attempts student or staff" on public.exam_attempts for select using (public.is_staff() or exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()));
create policy "student create own attempt" on public.exam_attempts for insert with check (exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()));
create policy "student update own attempt" on public.exam_attempts for update using (exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid())) with check (exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()));
create policy "grades read own or staff" on public.grades for select using (public.is_staff() or exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()));
create policy "staff manage grades" on public.grades for all using (public.is_staff()) with check (public.is_staff());
create policy "invoice read own or staff" on public.fee_invoices for select using (public.is_staff() or exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()));
create policy "admin manage invoices" on public.fee_invoices for all using (public.current_app_role() in ('admin','kepala_madrasah')) with check (public.current_app_role() in ('admin','kepala_madrasah'));
create policy "books read authenticated" on public.library_books for select using (auth.uid() is not null);
create policy "staff manage books" on public.library_books for all using (public.is_staff()) with check (public.is_staff());
create policy "loans read own or staff" on public.library_loans for select using (public.is_staff() or exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()));
create policy "staff manage loans" on public.library_loans for all using (public.is_staff()) with check (public.is_staff());
create policy "messages participants" on public.messages for select using (sender_id=auth.uid() or recipient_id=auth.uid() or public.current_app_role()='admin');
create policy "send own messages" on public.messages for insert with check (sender_id=auth.uid());
create policy "update received messages" on public.messages for update using (recipient_id=auth.uid() or public.current_app_role()='admin') with check (recipient_id=auth.uid() or public.current_app_role()='admin');
create policy "logs admin read" on public.activity_logs for select using (public.current_app_role()='admin');
create policy "authenticated log insert" on public.activity_logs for insert with check (actor_id=auth.uid());

insert into public.school_settings(school_name,academic_year) values('Madrasah Aliyah Miftahul Ulum Sucolor','2026/2027');


-- Modul tambahan dibundel agar instalasi baru mendapat fitur akademik terbaru.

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
