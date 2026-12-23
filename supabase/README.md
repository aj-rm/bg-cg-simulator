# Supabase

This directory holds the local configuration for your Supabase project, along with the migrations, functions, and seed data you add over time. Commit it to version control, but leave out local CLI state such as `.temp/` and any file with secrets, like `functions/.env`.

Run `supabase --help` to see what the CLI can do, or read the [local development guide](https://supabase.com/docs/guides/local-development).

[Supabase](https://supabase.com) is an open source Postgres development platform.

## Administration

Apply the migrations to the project (`supabase db push` for a linked project,
or `supabase db reset` for a disposable local database) before opening
`/admin/`. The account must already be present in `public.app_admins`; the
first administrator must be provisioned by a database owner. The panel uses
the signed-in user's credentials and database RLS policies, never a service
role key. Administrators can manage all application tables, including granting
or revoking administrator access, so grant this role only to trusted users.
Deleting records can cascade to related data. Profiles and administrators refer
to existing Supabase Auth users; creating them here does not create an account.
