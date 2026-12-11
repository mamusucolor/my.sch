# MA Miftahul Ulum Sucolor — Website & Portal Madrasah

React + Vite frontend, Supabase Auth/PostgreSQL backend, and separate RDM Kemenag v4 hosting link.

## Quick start

```bash
cp .env.example .env
# fill Supabase URL and Publishable/anon key
npm install
npm run dev
```

## Build

```bash
npm run build
npm run preview
```

## Supabase

- Fresh Supabase project: run `supabase/schema.sql` once.
- Existing project that already ran the previous site schema: run only `supabase/migrations/20261209_academic_modules.sql`.
- First administrator account is created in Supabase Authentication, then promoted in SQL Editor. Subsequent role changes are managed from the portal.
- Never use a Supabase service-role key in client-side environment variables.

## RDM

The provided `rdm-installer/index.php` belongs on separate PHP hosting that supports the requirements declared inside the installer. It is not executed by Vercel. Set `VITE_RDM_URL` after the independent RDM installation is complete.

See [DEPLOYMENT.md](DEPLOYMENT.md) for setup instructions and [rdm-installer/README.md](rdm-installer/README.md) for RDM hosting notes.
