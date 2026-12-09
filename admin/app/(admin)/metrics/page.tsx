import { revalidatePath } from 'next/cache';
import { requireAdmin } from '@/lib/auth';
import type { Metric } from '@/lib/types';

export const dynamic = 'force-dynamic';

const COLS = ['date', 'installs', 'uninstalls', 'active_installs', 'rating_avg', 'ratings_count', 'crashes'] as const;

function toRow(o: Record<string, string>) {
  const date = (o.date ?? '').trim();
  if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) return null;
  const n = (k: string) => {
    const v = Number((o[k] ?? '').trim());
    return Number.isFinite(v) && v >= 0 ? v : 0;
  };
  const rating = Number((o.rating_avg ?? '').trim());
  return {
    date,
    installs: Math.round(n('installs')),
    uninstalls: Math.round(n('uninstalls')),
    active_installs: Math.round(n('active_installs')),
    rating_avg: Number.isFinite(rating) && rating >= 1 && rating <= 5 ? rating : null,
    ratings_count: Math.round(n('ratings_count')),
    crashes: Math.round(n('crashes')),
  };
}

async function saveDay(formData: FormData) {
  'use server';
  const { supabase } = await requireAdmin();
  const o: Record<string, string> = {};
  COLS.forEach((c) => (o[c] = String(formData.get(c) ?? '')));
  const row = toRow(o);
  if (row) await supabase.from('metrics_daily').upsert(row);
  revalidatePath('/', 'layout');
}

async function importCsv(formData: FormData) {
  'use server';
  const { supabase } = await requireAdmin();
  const lines = String(formData.get('csv') ?? '').split(/\r?\n/).map((l) => l.trim()).filter(Boolean);
  if (lines.length < 2) return;
  const head = lines[0].split(',').map((h) => h.trim().toLowerCase());
  const rows = lines
    .slice(1, 2001)
    .map((line) => {
      const cells = line.split(',');
      const o: Record<string, string> = {};
      head.forEach((h, i) => (o[h] = cells[i] ?? ''));
      return toRow(o);
    })
    .filter((r): r is NonNullable<ReturnType<typeof toRow>> => r !== null);
  if (rows.length) await supabase.from('metrics_daily').upsert(rows);
  revalidatePath('/', 'layout');
}

async function removeDay(formData: FormData) {
  'use server';
  const { supabase } = await requireAdmin();
  await supabase.from('metrics_daily').delete().eq('date', String(formData.get('date') ?? ''));
  revalidatePath('/', 'layout');
}

export default async function MetricsPage() {
  const { supabase } = await requireAdmin();
  const { data } = await supabase.from('metrics_daily').select('*').order('date', { ascending: false }).limit(60);
  const rows = (data ?? []) as Metric[];
  const today = new Date().toISOString().slice(0, 10);
  return (
    <>
      <h1>Daily numbers</h1>
      <p className="sub">Copy these from Google Play Console (Statistics and Ratings). One row per day; saving the same date again replaces it.</p>

      <div className="two">
        <form className="card" action={saveDay}>
          <b>Add or update a day</b>
          <label>Date</label>
          <input name="date" type="date" defaultValue={today} required />
          <div className="grid" style={{ gridTemplateColumns: 'repeat(2, 1fr)' }}>
            {COLS.slice(1).map((c) => (
              <div key={c}>
                <label>{c.replace(/_/g, ' ')}</label>
                <input name={c} type="number" step={c === 'rating_avg' ? '0.01' : '1'} min="0" max={c === 'rating_avg' ? 5 : undefined} />
              </div>
            ))}
          </div>
          <p><button type="submit">Save day</button></p>
        </form>

        <form className="card" action={importCsv}>
          <b>Paste many days (CSV)</b>
          <p className="sub" style={{ margin: '6px 0' }}>First line must be the column names:</p>
          <code style={{ fontSize: 12, color: 'var(--gold2)' }}>{COLS.join(',')}</code>
          <textarea name="csv" placeholder={`${COLS.join(',')}\n2026-12-08,42,3,1180,4.7,210,0`} style={{ minHeight: 170, marginTop: 10 }} />
          <p><button type="submit">Import</button></p>
        </form>
      </div>

      <h2>Recent days</h2>
      <div className="card" style={{ overflowX: 'auto' }}>
        <table>
          <thead><tr><th>Date</th><th>Installs</th><th>Uninstalls</th><th>Active</th><th>Rating</th><th>Crashes</th><th /></tr></thead>
          <tbody>
            {rows.length === 0 && <tr><td colSpan={8} style={{ color: 'var(--sub)' }}>Nothing yet.</td></tr>}
            {rows.map((r) => (
              <tr key={r.date}>
                <td>{r.date}</td><td>{r.installs}</td><td>{r.uninstalls}</td><td>{r.active_installs}</td>
                <td>{r.rating_avg ?? '-'}</td><td>{r.crashes}</td>
                <td>
                  <form action={removeDay}>
                    <input type="hidden" name="date" value={r.date} />
                    <button className="danger" style={{ padding: '4px 10px' }}>Delete</button>
                  </form>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}
