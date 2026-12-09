'use client';

import { useEffect } from 'react';
import { createClient } from '@/lib/supabase/client';
import { IDLE_LOGOUT_MS } from '@/lib/constants';

/** Signs the admin out after 30 minutes without any activity. */
export default function IdleLogout() {
  useEffect(() => {
    let timer: ReturnType<typeof setTimeout>;
    const out = async () => {
      await createClient().auth.signOut();
      window.location.href = '/login';
    };
    const reset = () => {
      clearTimeout(timer);
      timer = setTimeout(out, IDLE_LOGOUT_MS);
    };
    const events = ['mousemove', 'keydown', 'click', 'scroll', 'touchstart'] as const;
    events.forEach((e) => window.addEventListener(e, reset, { passive: true }));
    reset();
    return () => {
      clearTimeout(timer);
      events.forEach((e) => window.removeEventListener(e, reset));
    };
  }, []);
  return null;
}
