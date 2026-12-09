import { createClient } from '@supabase/supabase-js';

// Public, read-only file the Aurum app downloads (only if the person turned update checks on).
// It uses the anon key, and Row Level Security only lets it see published items and 4 config keys.
export const revalidate = 300;

export async function GET() {
  const supabase = createClient(process.env.NEXT_PUBLIC_SUPABASE_URL!, process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!, {
    auth: { persistSession: false },
  });
  const [cfg, ann] = await Promise.all([
    supabase.from('app_config').select('key,value'),
    supabase.from('announcements').select('id,title,body,kind,link,published_at,expires_at').order('published_at', { ascending: false }).limit(30),
  ]);
  const config = Object.fromEntries((cfg.data ?? []).map((r: { key: string; value: string }) => [r.key, r.value]));
  const body = { version: 1, generatedAt: new Date().toISOString(), config, announcements: ann.data ?? [] };
  return new Response(JSON.stringify(body), {
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'public, s-maxage=300, stale-while-revalidate=3600',
      'access-control-allow-origin': '*',
    },
  });
}
