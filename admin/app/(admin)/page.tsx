import Chart from '@/components/Chart';
import { requireAdmin } from '@/lib/auth';
import type { Metric } from '@/lib/types';

export const dynamic = 'force-dynamic';

const num = (n: number) => n.toLocaleString('en-IN');

export default async function Dashboard() {
  const { supabase } = await requireAdmin();
  const [{ data: rows }, { count: annCount }, { count: fbCount }] = await Promise.all([
    supabase.from('metrics_daily').select('*').order('date', { ascending: false }).limit(90),
    supabase.from('announcements').select('*', { count: 'exact', head: true }).eq('published', true),
    supabase.from('feedback').select('*', { count: 'exact', head: true }).eq('resolved', false),
  ]);
  const data = ((rows ?? []) as Metric[]).slice().reverse(); // oldest first
  const latest = data[data.length - 1];
  const last30 = data.slice(-30);
  const sum = (k: keyof Metric) => last30.reduce((a, r) => a + Number(r[k] ?? 0), 0);
  const labels = data.map((r) => r.date.slice(5));
  const card = (t: string, series: { label: string; color: string; values: number[] }[]) => (
    <div className="card"><div style={{ marginBottom: 8, fontWeight: 700 }}>{t}</div><Chart labels={labels} series={series} /></div>
  );

  return (
    <>
      <h1>Dashboard</h1>
      <p className="sub">
        {latest ? `Numbers as of ${latest.date}.` : 'No numbers yet.'} Aurum collects nothing from phones, so these come from Google Play Console. Add them under Daily numbers.
      </p>

      <div className="grid">
        <div className="card kpi"><div className="label">Active installs</div><div className="value">{latest ? num(latest.active_installs) : '-'}</div><div className="note">+{num(sum('installs'))} new in 30 days</div></div>
        <div className="card kpi"><div className="label">Uninstalls, last 30 days</div><div className="value">{num(sum('uninstalls'))}</div></div>
        <div className="card kpi"><div className="label">Play rating</div><div className="value">{latest?.rating_avg ? Number(latest.rating_avg).toFixed(2) : '-'}</div><div className="note">{latest ? `${num(latest.ratings_count)} ratings` : ''}</div></div>
        <div className="card kpi"><div className="label">Crashes, last 30 days</div><div className="value">{num(sum('crashes'))}</div></div>
        <div className="card kpi"><div className="label">Open feedback</div><div className="value">{fbCount ?? 0}</div></div>
        <div className="card kpi"><div className="label">Live announcements</div><div className="value">{annCount ?? 0}</div></div>
      </div>

      <h2>Trends</h2>
      {data.length < 2 ? (
        <div className="notice">Add at least two days of numbers to see trends.</div>
      ) : (
        <div className="two">
          {card('Installs and uninstalls (daily)', [{ label: 'Installs', color: '#d4af37', values: data.map((r) => r.installs) }, { label: 'Uninstalls', color: '#e07a5f', values: data.map((r) => r.uninstalls) }])}
          {card('Active installs', [{ label: 'Active', color: '#f0d27a', values: data.map((r) => r.active_installs) }])}
          {card('Crashes (daily)', [{ label: 'Crashes', color: '#e07a5f', values: data.map((r) => r.crashes) }])}
        </div>
      )}
    </>
  );
}
