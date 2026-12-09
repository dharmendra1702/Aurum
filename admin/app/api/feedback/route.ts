import { createClient } from '@supabase/supabase-js';

// Optional "Report a problem" from the app. Insert-only for the anon key (see schema.sql).
export const dynamic = 'force-dynamic';

const cors = {
  'access-control-allow-origin': '*',
  'access-control-allow-methods': 'POST, OPTIONS',
  'access-control-allow-headers': 'content-type',
};

export async function OPTIONS() {
  return new Response(null, { status: 204, headers: cors });
}

export async function POST(req: Request) {
  let b: Record<string, unknown> = {};
  try {
    b = await req.json();
  } catch {
    return new Response('bad request', { status: 400, headers: cors });
  }
  const message = String(b.message ?? '').trim().slice(0, 1000);
  if (message.length < 3) return new Response('bad request', { status: 400, headers: cors });
  const contact = String(b.contact ?? '').trim().slice(0, 120) || null;
  const app_version = String(b.version ?? '').trim().slice(0, 20) || null;
  const supabase = createClient(process.env.NEXT_PUBLIC_SUPABASE_URL!, process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!, {
    auth: { persistSession: false },
  });
  const { error } = await supabase.from('feedback').insert({ message, contact, app_version });
  return new Response(error ? 'error' : 'ok', { status: error ? 500 : 200, headers: cors });
}
