import Link from 'next/link';

/** Frame for the deletion pages: studio name, one readable column, no script. */
export function DeletionShell({ children }: { children: React.ReactNode }) {
  return (
    <div className="mx-auto flex min-h-[100dvh] max-w-[680px] flex-col px-6">
      <header className="flex h-[72px] items-center">
        <Link href="/" className="text-[17px] font-bold tracking-tight text-site-ink">
          Mindberzerk Studio
        </Link>
      </header>
      <main className="flex-1 pb-20 pt-10">{children}</main>
      <footer className="flex flex-wrap gap-x-6 gap-y-2 border-t border-site-line py-8 text-sm font-medium text-site-ink-3">
        <span>© 2026 Mindberzerk Studio</span>
        <Link className="transition hover:text-site-ink" href="/delete-account">Delete account</Link>
        <a className="transition hover:text-site-ink" href="mailto:info@mindberzerk.com">info@mindberzerk.com</a>
      </footer>
    </div>
  );
}
