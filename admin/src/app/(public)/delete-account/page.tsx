import type { Metadata } from 'next';
import Link from 'next/link';
import { DeletionShell } from '@/components/site/deletion-shell';
import { DELETION, deletionPath } from '@/lib/studio/deletion';

/**
 * mindberzerk.com/delete-account. Google Play's Data safety form links here and
 * to the per-app pages below it. Public through DELETION_PATHS in proxy.ts.
 */
export const metadata: Metadata = {
  title: 'Delete your account | Mindberzerk Studio',
  description: 'How to delete your account and data in any Mindberzerk Studio app.',
};

export default function DeleteAccountIndex() {
  return (
    <DeletionShell>
      <h1 className="text-[clamp(32px,5vw,46px)] font-bold leading-[1.1]">Delete your account</h1>
      <p className="mt-4 text-[17px] leading-relaxed">
        Choose your app. Every app here is made by Mindberzerk Studio.
      </p>
      <ul className="mt-9 overflow-hidden rounded-[20px] border border-site-line bg-site-card">
        {DELETION.map((d) => (
          <li key={d.slug} className="border-b border-site-line last:border-b-0">
            <Link
              href={deletionPath(d.slug)}
              className="flex min-h-[60px] items-center justify-between gap-4 px-5 py-4 text-[16px] font-semibold text-site-ink transition hover:bg-site-lav"
            >
              {d.name}
              <span aria-hidden className="text-site-ink-3">›</span>
            </Link>
          </li>
        ))}
      </ul>
      <p className="mt-7 text-[15px] leading-relaxed">
        Another app? Email{' '}
        <a className="font-semibold text-site-accent" href="mailto:info@mindberzerk.com?subject=Delete%20my%20account">
          info@mindberzerk.com
        </a>{' '}
        with the app&apos;s name and the email you signed up with. We delete the account within 30 days.
      </p>
    </DeletionShell>
  );
}
