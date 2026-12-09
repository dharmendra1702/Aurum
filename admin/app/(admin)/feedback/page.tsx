import { revalidatePath } from 'next/cache';
import { requireAdmin } from '@/lib/auth';
import type { Feedback } from '@/lib/types';

export const dynamic = 'force-dynamic';

async function setResolved(formData: FormData) {
  'use server';
  const { supabase } = await requireAdmin();
  await supabase.from('feedback').update({ resolved: formData.get('to') === '1' }).eq('id', String(formData.get('id')));
  revalidatePath('/feedback');
}

async function remove(formData: FormData) {
  'use server';
  const { supabase } = await requireAdmin();
  await supabase.from('feedback').delete().eq('id', String(formData.get('id')));
  revalidatePath('/feedback');
}

export default async function FeedbackPage() {
  const { supabase } = await requireAdmin();
  const { data } = await supabase.from('feedback').select('*').order('created_at', { ascending: false }).limit(200);
  const rows = (data ?? []) as Feedback[];
  return (
    <>
      <h1>Feedback</h1>
      <p className="sub">Messages people chose to send from the app (Settings, Report a problem). They contain only the text they typed, an optional contact, and the app version. Never transactions or SMS.</p>
      <div className="card" style={{ overflowX: 'auto' }}>
        <table>
          <thead><tr><th>Message</th><th>Contact</th><th>Version</th><th>Date</th><th>Status</th><th /></tr></thead>
          <tbody>
            {rows.length === 0 && <tr><td colSpan={6} style={{ color: 'var(--sub)' }}>Nothing yet.</td></tr>}
            {rows.map((f) => (
              <tr key={f.id}>
                <td style={{ whiteSpace: 'pre-wrap', maxWidth: 420 }}>{f.message}</td>
                <td>{f.contact ?? '-'}</td>
                <td>{f.app_version ?? '-'}</td>
                <td>{f.created_at.slice(0, 10)}</td>
                <td><span className={`tag ${f.resolved ? 'off' : 'on'}`}>{f.resolved ? 'DONE' : 'OPEN'}</span></td>
                <td className="row">
                  <form action={setResolved}><input type="hidden" name="id" value={f.id} /><input type="hidden" name="to" value={f.resolved ? '0' : '1'} /><button className="ghost" style={{ padding: '4px 10px' }}>{f.resolved ? 'Reopen' : 'Mark done'}</button></form>
                  <form action={remove}><input type="hidden" name="id" value={f.id} /><button className="danger" style={{ padding: '4px 10px' }}>Delete</button></form>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}
