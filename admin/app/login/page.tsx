import { redirect } from 'next/navigation';
import { createClient } from '@/lib/supabase/server';

async function signIn(formData: FormData) {
  'use server';
  const supabase = await createClient();
  const { error } = await supabase.auth.signInWithPassword({
    email: String(formData.get('email') ?? '').trim(),
    password: String(formData.get('password') ?? ''),
  });
  if (error) redirect('/login?error=bad');
  redirect('/');
}

export default async function LoginPage({ searchParams }: { searchParams: Promise<{ error?: string }> }) {
  const { error } = await searchParams;
  return (
    <div className="login">
      <form className="card" action={signIn}>
        <div className="brand" style={{ fontSize: 22 }}>
          Aurum Admin
          <small>by Dharma Web Services</small>
        </div>
        <label htmlFor="email">Email</label>
        <input id="email" name="email" type="email" autoComplete="username" required />
        <label htmlFor="password">Password</label>
        <input id="password" name="password" type="password" autoComplete="current-password" required />
        {error === 'bad' && <p className="error">Wrong email or password.</p>}
        {error === 'not-admin' && <p className="error">This account is not an admin.</p>}
        <p style={{ marginTop: 18 }}>
          <button type="submit" style={{ width: '100%' }}>
            Sign in
          </button>
        </p>
      </form>
    </div>
  );
}
