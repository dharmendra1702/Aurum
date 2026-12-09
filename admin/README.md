# Aurum Admin

Web admin console for Aurum (Next.js 15, Supabase Auth, Vercel). Same design and
security model as OwnPath Admin.

What it does
- **Dashboard and Daily numbers:** installs, uninstalls, rating and crashes copied from Google Play Console.
- **Announcements:** short news shown in the app to people who turned update checks on.
- **App settings:** minimum version, latest version, update link and a notice banner.
- **Feedback:** problem reports people chose to send from the app.

Privacy: Aurum never sends transactions, balances or SMS anywhere. The app only
(1) downloads the public `/api/content` file when you turn on "Check for updates",
sending nothing, and (2) posts a message you type in "Report a problem".

## Setup (about 10 minutes)

1. Create a project at supabase.com.
2. SQL Editor: paste and run `supabase/schema.sql`, then
   `insert into admins(email) values ('you@example.com');`
3. Authentication, Users: add that email with a password. In Authentication
   settings, turn **off** "Allow new users to sign up".
4. Vercel: import this repo, set **Root Directory** to `admin`, and add
   `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY`
   (Supabase, Project Settings, API). Use the anon key only, never service_role.
5. Deploy, sign in, then set the app's `kAdminUrl` in `lib/config.dart` to your Vercel URL.

Security: every page and action calls `requireAdmin()`, RLS allows only listed
admins to write, public reads are limited to published items and four config
keys, feedback is insert-only for the app, and sessions end after 30 idle minutes.

Local: `cp .env.example .env.local`, fill it in, `npm install && npm run dev`.
