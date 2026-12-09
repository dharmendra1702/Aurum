import { revalidatePath } from 'next/cache';
import { requireAdmin } from '@/lib/auth';
import type { Announcement } from '@/lib/types';

export const dynamic = 'force-dynamic';

function cleanLink(v: FormDataEntryValue | null): string | null {
  const s = String(v ?? '').trim();
  if (!s) return null;
  try {
    const u = new URL(s);
    return u.protocol === 'https:' ? u.toString() : null;
  } catch {
    return null;
  }
}

async function create(formData: FormData) {
  'use server';
  const { supabase } = await requireAdmin();
  const title = String(formData.get('title') ?? '').trim().slice(0, 120);
  if (!title) return;
  const kind = String(formData.get('kind') ?? 'news');
  const expires = String(formData.get('expires_at') ?? '').trim();
  await supabase.from('announcements').insert({
    title,
    body: String(formData.get('body') ?? '').trim().slice(0, 1000),
    kind: ['news', 'update', 'tip'].includes(kind) ? kind : 'news',
    link: cleanLink(formData.get('link')),
    published: formData.get('published') === 'on',
    expires_at: expires ? new Date(expires).toISOString() : null,
  });
  revalidatePath('/announcements');
}

async function toggle(formData: FormData) {
  'use server';
  const { supabase } = await requireAdmin();
  await supabase.from('announcements').update({ published: formData.get('to') === '1' }).eq('id', String(formData.get('id')));
  revalidatePath('/announcements');
}

async function remove(formData: FormData) {
  'use server';
  const { supabase } = await requireAdmin();
  await supabase.from('announcements').delete().eq('id', String(formData.get('id')));
  revalidatePath('/announcements');
}

export default async function AnnouncementsPage() {
  const { supabase } = await requireAdmin();
  const { data } = await supabase.from('announcements').select('*').order('published_at', { ascending: false }).limit(100);
  const rows = (data ?? []) as Announcement[];
  return (
    <>
      <h1>Announcements</h1>
      <p className="sub">Shown in the app under Settings, only to people who turned update checks on. Keep them short and kind.</p>

      <form className="card" action={create}>
        <b>New announcement</b>
        <label>Title</label>
        <input name="title" maxLength={120} required />
        <label>Message</label>
        <textarea name="body" maxLength={1000} style={{ minHeight: 90, fontFamily: 'inherit' }} />
        <div className="two" style={{ gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))' }}>
          <div><label>Type</label><select name="kind" defaultValue="news"><option value="news">News</option><option value="update">App update</option><option value="tip">Tip</option></select></div>
          <div><label>Link (https only, optional)</label><input name="link" type="url" placeholder="https://" /></div>
          <div><label>Hide after (optional)</label><input name="expires_at" type="date" /></div>
        </div>
        <label style={{ display: 'flex', gap: 8, alignItems: 'center' }}><input type="checkbox" name="published" style={{ width: 'auto' }} /> Publish right away</label>
        <p><button type="submit">Save</button></p>
      </form>

      <h2>All announcements</h2>
      <div className="card" style={{ overflowX: 'auto' }}>
        <table>
          <thead><tr><th>Title</th><th>Type</th><th>Status</th><th>Date</th><th /></tr></thead>
          <tbody>
            {rows.length === 0 && <tr><td colSpan={5} style={{ color: 'var(--sub)' }}>Nothing yet.</td></tr>}
            {rows.map((a) => (
              <tr key={a.id}>
                <td><b>{a.title}</b><div style={{ color: 'var(--sub)', fontSize: 13 }}>{a.body.slice(0, 110)}</div></td>
                <td>{a.kind}</td>
                <td><span className={`tag ${a.published ? 'on' : 'off'}`}>{a.published ? 'LIVE' : 'DRAFT'}</span></td>
                <td>{a.published_at.slice(0, 10)}</td>
                <td className="row">
                  <form action={toggle}><input type="hidden" name="id" value={a.id} /><input type="hidden" name="to" value={a.published ? '0' : '1'} /><button className="ghost" style={{ padding: '4px 10px' }}>{a.published ? 'Unpublish' : 'Publish'}</button></form>
                  <form action={remove}><input type="hidden" name="id" value={a.id} /><button className="danger" style={{ padding: '4px 10px' }}>Delete</button></form>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}
