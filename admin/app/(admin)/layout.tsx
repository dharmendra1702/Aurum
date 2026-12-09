import Link from 'next/link';
import { redirect } from 'next/navigation';
import { requireAdmin } from '@/lib/auth';
import IdleLogout from '@/components/IdleLogout';

async function signOut() {
  'use server';
  const { supabase } = await requireAdmin();
  await supabase.auth.signOut();
  redirect('/login');
}

export default async function AdminLayout({ children }: { children: React.ReactNode }) {
  const { user } = await requireAdmin();
  return (
    <div className="shell">
      <IdleLogout />
      <aside className="side">
        <div className="brand">
          Aurum Admin
          <small>by Dharma Web Services</small>
        </div>
        <Link className="nav" href="/">Dashboard</Link>
        <Link className="nav" href="/metrics">Daily numbers</Link>
        <Link className="nav" href="/announcements">Announcements</Link>
        <Link className="nav" href="/feedback">Feedback</Link>
        <Link className="nav" href="/config">App settings</Link>
        <div className="grow" />
        <div style={{ color: 'var(--sub)', fontSize: 12, padding: '0 12px' }}>{user.email}</div>
        <form action={signOut}>
          <button className="ghost" style={{ width: '100%', marginTop: 8 }}>Sign out</button>
        </form>
      </aside>
      <main className="main">{children}</main>
    </div>
  );
}
