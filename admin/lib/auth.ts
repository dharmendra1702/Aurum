import { redirect } from 'next/navigation';
import { createClient } from '@/lib/supabase/server';

/** Signed in AND listed in the admins table, or redirect. Every page and action calls this. */
export async function requireAdmin() {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) redirect('/login');
  const { data: ok } = await supabase.rpc('is_admin');
  if (ok !== true) redirect('/login?error=not-admin');
  return { supabase, user };
}
