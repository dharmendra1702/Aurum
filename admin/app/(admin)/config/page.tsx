import { revalidatePath } from 'next/cache';
import { requireAdmin } from '@/lib/auth';
import { CONFIG_KEYS } from '@/lib/constants';

export const dynamic = 'force-dynamic';

async function save(formData: FormData) {
  'use server';
  const { supabase } = await requireAdmin();
  for (const { key } of CONFIG_KEYS) {
    const value = String(formData.get(key) ?? '').trim().slice(0, 300);
    if (value) await supabase.from('app_config').upsert({ key, value });
    else await supabase.from('app_config').delete().eq('key', key);
  }
  revalidatePath('/config');
}

export default async function ConfigPage() {
  const { supabase } = await requireAdmin();
  const { data } = await supabase.from('app_config').select('*');
  const map = Object.fromEntries((data ?? []).map((r: { key: string; value: string }) => [r.key, r.value]));
  return (
    <>
      <h1>App settings</h1>
      <p className="sub">Small switches the app reads from the public content file. Only people who turned update checks on in the app will see them.</p>
      <form className="card" action={save} style={{ maxWidth: 640 }}>
        {CONFIG_KEYS.map((c) => (
          <div key={c.key}>
            <label htmlFor={c.key}>{c.label}</label>
            <input id={c.key} name={c.key} defaultValue={map[c.key] ?? ''} />
            <div style={{ color: 'var(--sub)', fontSize: 12, marginTop: 3 }}>{c.hint}</div>
          </div>
        ))}
        <p><button type="submit">Save settings</button></p>
      </form>
    </>
  );
}
