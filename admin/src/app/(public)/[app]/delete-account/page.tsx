import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { DeletionShell } from '@/components/site/deletion-shell';
import { DELETION } from '@/lib/studio/deletion';

export const dynamicParams = false;

export function generateStaticParams() {
  return DELETION.map((d) => ({ app: d.slug }));
}

type Props = { params: Promise<{ app: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { app } = await params;
  const d = DELETION.find((x) => x.slug === app);
  if (!d) return {};
  return {
    title: `Delete your ${d.name} account | Mindberzerk Studio`,
    description: `How to delete your ${d.name} account and data, what is deleted and what is kept.`,
  };
}

const H2 = 'text-[22px] font-bold';
const LIST = 'mt-3 list-disc space-y-2 pl-5 text-[16px] leading-relaxed';

export default async function DeleteAccountPage({ params }: Props) {
  const { app } = await params;
  const d = DELETION.find((x) => x.slug === app);
  if (!d) notFound();

  const mail = (subject: string) =>
    `mailto:${d.email}?subject=${encodeURIComponent(`${subject}: ${d.name}`)}`;

  return (
    <DeletionShell>
      <p className="text-[14px] font-semibold text-site-ink-3">{d.name}, by Mindberzerk Studio</p>
      <h1 className="mt-2 text-[clamp(32px,5vw,46px)] font-bold leading-[1.1]">
        Delete your account
      </h1>

      <section className="mt-10">
        <h2 className={H2}>How to ask</h2>
        <ol className="mt-3 list-decimal space-y-2 pl-5 text-[16px] leading-relaxed">
          <li>
            Email{' '}
            <a className="font-semibold text-site-accent" href={mail('Delete my account')}>
              {d.email}
            </a>{' '}
            with the subject &ldquo;Delete my account&rdquo;.
          </li>
          <li>Tell us {d.identify}.</li>
          <li>We may reply to check the account is yours.</li>
        </ol>
        <p className="mt-3 text-[16px] leading-relaxed">
          We delete it within 30 days and email you when it is done.
        </p>
        <a
          href={mail('Delete my account')}
          className="mt-6 inline-flex min-h-[48px] items-center rounded-full bg-site-solid px-6 text-[15px] font-semibold text-site-solid-ink transition hover:bg-site-solid-hover"
        >
          Email a deletion request
        </a>
      </section>

      <section className="mt-11">
        <h2 className={H2}>What is deleted</h2>
        <ul className={LIST}>
          {d.deleted.map((t) => (
            <li key={t}>{t}</li>
          ))}
        </ul>
      </section>

      <section className="mt-11">
        <h2 className={H2}>What is kept, and for how long</h2>
        <ul className={LIST}>
          {d.kept.map((t) => (
            <li key={t}>{t}</li>
          ))}
        </ul>
      </section>

      <section id="data" className="mt-11 scroll-mt-8">
        <h2 className={H2}>Delete some data, keep your account</h2>
        <p className="mt-3 text-[16px] leading-relaxed">
          Email{' '}
          <a className="font-semibold text-site-accent" href={mail('Delete some of my data')}>
            {d.email}
          </a>{' '}
          with the subject &ldquo;Delete some of my data&rdquo; and say what to remove, for example{' '}
          {d.partial}. We remove it within 30 days. Your account stays open.
        </p>
      </section>
    </DeletionShell>
  );
}
