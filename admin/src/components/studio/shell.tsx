'use client';

import * as React from 'react';
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';

import { ThemeToggle } from '@/components/site/theme-toggle';
import { signOut } from '@/lib/core/firebase-client';
import { MANAGED, appMeta } from '@/lib/core/registry';

/**
 * THE SHELL, studio and per-app.
 *
 * `app/components/shell.tsx` is still the console frame: dark-only, built on
 * the `surface-*` tokens, wrapping the per-app screens that have not been
 * redesigned yet. This is the same navigation in the soft register, and it now
 * takes an optional `app`, which is how the console frame gets retired one
 * screen at a time rather than in one unreviewable change.
 *
 * A screen migrates by swapping `Shell` for `StudioShell`. When the last one
 * has moved, `app/components/shell.tsx` is deleted.
 *
 * ## `data-surface="soft"` LIVES HERE, ON THE ROOT
 *
 * `globals.css` keys the page canvas off that attribute, because `body` is
 * painted `surface-0` for the console and `html` is pinned to dark. Putting the
 * marker on this component rather than on a route layout means a screen gets
 * the correct canvas by using this shell, and cannot get it wrong by forgetting
 * a layout file. A per-app route layout would have been worse than wrong: it
 * would have lit up every sibling screen that is still dark.
 *
 * ## THE APP SECTION IS TINTED BY THE REGISTRY
 *
 * `AppMeta.tint` carries no status meaning, which is exactly why it is safe for
 * recognition. The section's left border, the active item's wash and the slab
 * on the page all use it, so which app you are inside is legible from colour
 * before you read a label.
 */

const STUDIO_NAV = [
  {
    href: '/dashboard',
    label: 'Dashboard',
    icon: (
      <>
        <rect x="2" y="2" width="5" height="5" rx="1.2" />
        <rect x="9" y="2" width="5" height="5" rx="1.2" />
        <rect x="2" y="9" width="5" height="5" rx="1.2" />
        <rect x="9" y="9" width="5" height="5" rx="1.2" />
      </>
    ),
  },
  {
    href: '/site',
    label: 'Site content',
    icon: (
      <>
        <rect x="2" y="3" width="12" height="10" rx="2" />
        <path d="M2 6.5h12" />
      </>
    ),
  },
  {
    href: '/legal/studio',
    label: 'Studio legal',
    icon: (
      <>
        <path d="M4 2.5h5l3 3v8a1 1 0 01-1 1H4a1 1 0 01-1-1v-10a1 1 0 011-1z" />
        <path d="M6 8.5h4M6 11h4" />
      </>
    ),
  },
  {
    // The STUDIO's apps, not the launcher's third-party list. That one lives at
    // /apps/g-launcher/registry and stays there.
    href: '/registry',
    label: 'App registry',
    icon: (
      <>
        <rect x="2" y="2.5" width="12" height="11" rx="2" />
        <path d="M2 6h12M6 6v7.5" />
      </>
    ),
  },
];

/**
 * ICONS FOR THE SUB NAV, one per screen.
 *
 * Every item below the app used to be text at one size, so a rail of eleven
 * links had nothing findable by shape and you read all of them every time. Same
 * 16 box and 1.6 stroke as the studio nav above, so the two halves are one
 * navigation rather than a list bolted under a menu.
 */
const GLYPH: Record<string, React.ReactNode> = {
  gauge: (
    <>
      <path d="M2.5 11.5a5.5 5.5 0 1111 0" />
      <path d="M8 11.5l2.6-3.4" />
      <circle cx="8" cy="11.5" r="0.9" />
    </>
  ),
  overview: (
    <>
      <rect x="2" y="2.5" width="12" height="11" rx="2" />
      <path d="M2 6.5h12" />
    </>
  ),
  coverage: (
    <>
      <path d="M2.5 4.5h4l1.2 1.6H13.5v6.4a1 1 0 01-1 1h-9a1 1 0 01-1-1z" />
      <path d="M5.5 9.5h5" />
    </>
  ),
  storage: (
    <>
      <ellipse cx="8" cy="4" rx="5.5" ry="2" />
      <path d="M2.5 4v8c0 1.1 2.5 2 5.5 2s5.5-.9 5.5-2V4" />
      <path d="M2.5 8c0 1.1 2.5 2 5.5 2s5.5-.9 5.5-2" />
    </>
  ),
  learn: (
    <>
      <circle cx="8" cy="8" r="6" />
      <path d="M8 11.5v.01M6.5 6.2A1.6 1.6 0 018 5.2c1 0 1.7.6 1.7 1.5 0 1.3-1.7 1.3-1.7 2.6" />
    </>
  ),
  brand: (
    <>
      <path d="M8 2l5.2 2.4v4.2c0 2.6-2.1 4.4-5.2 5.4-3.1-1-5.2-2.8-5.2-5.4V4.4z" />
    </>
  ),
  cdn: (
    <>
      <path d="M4.6 12.5a3 3 0 01-.3-6 4 4 0 017.7-1 2.8 2.8 0 01.3 5.5" />
      <path d="M8 8v5.5M6 11.6L8 13.6l2-2" />
    </>
  ),
  upload: (
    <>
      <path d="M8 12.5V3.5M5.4 6.1L8 3.5l2.6 2.6" />
      <path d="M2.8 12.8v.7h10.4v-.7" />
    </>
  ),
  commerce: (
    <>
      <path d="M2.5 3.5h1.8l1.5 7h6.2l1.5-5H5" />
      <circle cx="6.6" cy="13" r="1" />
      <circle cx="11.6" cy="13" r="1" />
    </>
  ),
  // An hourglass: a free trial runs out.
  trials: (
    <>
      <path d="M4.5 2.5h7M4.5 13.5h7" />
      <path d="M5.5 2.5c0 3 5 3.5 5 5.5s-5 2.5-5 5.5M10.5 2.5c0 3-5 3.5-5 5.5s5 2.5 5 5.5" />
    </>
  ),
  bundles: (
    <>
      <rect x="2.5" y="5.5" width="11" height="8" rx="1.5" />
      <path d="M2.5 8.5h11M8 5.5v8" />
    </>
  ),
  config: (
    <>
      <path d="M3 5h10M3 8h10M3 11h10" />
      <circle cx="6" cy="5" r="1.4" />
      <circle cx="10.5" cy="11" r="1.4" />
    </>
  ),
  analytics: (
    <>
      <path d="M2.5 13.5h11" />
      <path d="M4.5 11V7M7.5 11V3.5M10.5 11V8.5" />
    </>
  ),
  legal: (
    <>
      <path d="M4 2.5h5l3 3v8a1 1 0 01-1 1H4a1 1 0 01-1-1v-10a1 1 0 011-1z" />
      <path d="M6 8.5h4M6 11h4" />
    </>
  ),
  architecture: (
    <>
      <rect x="5.5" y="2" width="5" height="3.5" rx="1" />
      <rect x="1.5" y="10.5" width="4.5" height="3.5" rx="1" />
      <rect x="10" y="10.5" width="4.5" height="3.5" rx="1" />
      <path d="M8 5.5v2.8M3.8 10.5V8.3h8.4v2.2" />
    </>
  ),
  registry: (
    <>
      <rect x="2" y="2.5" width="12" height="11" rx="2" />
      <path d="M2 6h12M6 6v7.5" />
    </>
  ),
  distros: (
    <>
      <rect x="2.5" y="2.5" width="11" height="8" rx="1.5" />
      <path d="M5.5 13.5h5" />
    </>
  ),
  icons: (
    <>
      <rect x="2.5" y="2.5" width="4.5" height="4.5" rx="1.2" />
      <rect x="9" y="2.5" width="4.5" height="4.5" rx="1.2" />
      <rect x="2.5" y="9" width="4.5" height="4.5" rx="1.2" />
      <rect x="9" y="9" width="4.5" height="4.5" rx="1.2" />
    </>
  ),
};

interface Section {
  label: string;
  /** Absent means the screen does not exist yet. Rendered, not linked. */
  href?: string;
  /** Key into [GLYPH]. */
  icon: string;
}

/**
 * TWO GROUPS, and the reason is arithmetic before it is taste.
 *
 * It was four: Content, Delivery, Store, App. For G Recovery that produced
 * fifteen lines in the rail for eleven destinations, and the footer with Sign
 * out fell off the bottom of a laptop screen. Store held one item and Delivery
 * held two, which is more heading than list.
 *
 * The split that survives is the one a person actually navigates by: CONTENT is
 * what you write and publish, MANAGE is everything else about the app. Overview
 * stays ungrouped above both, because it is where you land.
 */
function sectionsFor(app: string): { label: string; items: Section[] }[] {
  // G VPN'S CONTENT IS ITS SERVER LIST, which lives in a Worker rather than
  // the bucket, so the bucket screens (CDN objects, upload, commerce) have
  // nothing to show for it and are left out rather than shown empty.
  if (app === 'g-vpn') {
    return [
      {
        label: '',
        items: [
          { label: 'Overview', href: `/apps/${app}`, icon: 'overview' },
          { label: 'Live map', href: `/apps/${app}/live`, icon: 'analytics' },
        ],
      },
      {
        label: 'Servers',
        items: [
          { label: 'Servers', href: `/apps/${app}/servers`, icon: 'cdn' },
          { label: 'Sources', href: `/apps/${app}/sources`, icon: 'config' },
          { label: 'ISPs', href: `/apps/${app}/isps`, icon: 'analytics' },
          { label: 'Providers', href: `/apps/${app}/providers`, icon: 'config' },
          { label: 'G Servers', href: `/apps/${app}/gservers`, icon: 'cdn' },
        ],
      },
      {
        label: 'Manage',
        items: [
          { label: 'Analytics', href: `/apps/${app}/analytics`, icon: 'analytics' },
          // Landing page links (stores, minimum Android) in Remote Config.
          { label: 'Config', href: `/apps/${app}/config`, icon: 'config' },
          { label: 'Legal', href: `/apps/${app}/legal`, icon: 'legal' },
        ],
      },
    ];
  }
  return [
    { label: '', items: [{ label: 'Overview', href: `/apps/${app}`, icon: 'overview' }] },
    {
      label: 'Content',
      items: [
        ...(app === 'g-launcher'
          ? [
              { label: 'Distros', href: `/apps/${app}/distros`, icon: 'distros' },
              { label: 'Icons', href: `/apps/${app}/icons`, icon: 'icons' },
            ]
          : []),
        // COVERAGE FIRST. It is the screen this app's whole pipeline exists for.
        // Storage second, because it is what a person reads first. Learn is the
        // short answer behind an info icon rather than a manual, so it sits
        // under both.
        ...(app === 'g-recovery'
          ? [
              { label: 'Coverage', href: `/apps/${app}/coverage`, icon: 'coverage' },
              { label: 'Storage', href: `/apps/${app}/storage`, icon: 'storage' },
              { label: 'Learn', href: `/apps/${app}/learn`, icon: 'learn' },
              { label: 'Brand guidance', href: `/apps/${app}/guides`, icon: 'brand' },
              // NUMBERS THE APP COMPILES TODAY, published as a registry pack.
              //
              // Six thresholds that currently need a release to change, two of
              // which are already known wrong: the video bitrate floor rejects
              // screen recordings that would compress well, and the image size
              // floor disagreed with itself across two call sites until it was
              // made shared.
              { label: 'Tunables', href: `/apps/${app}/tunables`, icon: 'config' },
              // The phones a benchmark run is ranked among, and the tiers.
              { label: 'Benchmarks', href: `/apps/${app}/benchmarks`, icon: 'gauge' },
            ]
          : []),
      ],
    },
    {
      label: 'Manage',
      items: [
        { label: 'CDN objects', href: `/apps/${app}/packs`, icon: 'cdn' },
        // An escape hatch that publishes any pack type by hand, so it belongs
        // beside the objects rather than beside the editors.
        { label: 'Upload pack', href: `/apps/${app}/publish`, icon: 'upload' },
        // G Recovery sells nothing: Pro was retired in 3.0.0, so it has no
        // Commerce page. Bundles are launcher only, a named list of paid packs.
        ...(app !== 'g-recovery'
          ? [{ label: 'Commerce', href: `/apps/${app}/commerce`, icon: 'commerce' }]
          : []),
        ...(app === 'g-launcher'
          ? [
              { label: 'Bundles', href: `/apps/${app}/bundles`, icon: 'bundles' },
              // One free day per phone, kept by the glauncher-trials Worker.
              { label: 'Trials', href: `/apps/${app}/trials`, icon: 'trials' },
            ]
          : []),
        { label: 'Config', href: `/apps/${app}/config`, icon: 'config' },
        { label: 'Analytics', href: `/apps/${app}/analytics`, icon: 'analytics' },
        // STORE LISTING IS A CHECKLIST, NOT A FORM. Play owns those fields;
        // what this panel can own is which are outstanding and why each one
        // matters, which otherwise lives in a chat log.
        ...(app === 'g-recovery'
          ? [{ label: 'Store listing', href: `/apps/${app}/listing`, icon: 'analytics' }]
          : []),
        ...(app === 'g-launcher'
          ? [{ label: 'Registry', href: `/apps/${app}/registry`, icon: 'registry' }]
          : []),
        { label: 'Legal', href: `/apps/${app}/legal`, icon: 'legal' },
        { label: 'Architecture', href: `/apps/${app}/architecture`, icon: 'architecture' },
      ],
    },
  ];
}

export function StudioShell({ app, children }: { app?: string; children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();

  const [navOpen, setNavOpen] = React.useState(false);

  /**
   * CLOSE ON NAVIGATION, keyed on the path rather than on a click handler.
   *
   * A handler on every Link would be twenty call sites and would miss the ones
   * inside `sectionsFor`. The path changing IS the event: it covers the rail,
   * the browser's back button and any future link added to the tree.
   */
  React.useEffect(() => setNavOpen(false), [pathname]);

  // Escape closes it, and the page behind does not scroll while it is open.
  React.useEffect(() => {
    if (!navOpen) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setNavOpen(false);
    };
    document.addEventListener('keydown', onKey);
    const prev = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    return () => {
      document.removeEventListener('keydown', onKey);
      document.body.style.overflow = prev;
    };
  }, [navOpen]);

  async function out() {
    await signOut();
    router.replace('/admin');
    router.refresh();
  }

  /**
   * PREFIX MATCH, not equality, so a pack detail two levels deep still lights
   * its section. An app's Overview is the parent of every other app page, so
   * it lights only on an exact match.
   */
  const active = (href: string) =>
    pathname === href || (!/^\/apps\/[^/]+$/.test(href) && pathname.startsWith(`${href}/`));

  const meta = app ? appMeta(app) : undefined;

  const item = (on: boolean) =>
    `flex h-10 items-center gap-3 rounded-[10px] px-3 text-[14px] transition ${
      on
        ? 'bg-site-sunk font-semibold text-site-ink'
        : 'font-medium text-site-ink-2 hover:bg-site-sunk/60 hover:text-site-ink'
    }`;

  const glyph = (node: React.ReactNode) => (
    <svg
      width="16"
      height="16"
      viewBox="0 0 16 16"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.6"
      strokeLinecap="round"
      strokeLinejoin="round"
      className="shrink-0"
      aria-hidden
    >
      {node}
    </svg>
  );

  /**
   * THE TOP BAR'S PLACES: the studio, then one tab per managed app. The app a
   * page belongs to is underlined, the way Airbnb marks the section a host is
   * in. Rendered in the bar from md up and at the top of the drawer below it.
   */
  const places = [
    { id: 'studio', label: 'Studio', href: '/dashboard', on: !app },
    ...MANAGED.map((a) => ({ id: a.id, label: a.name, href: `/apps/${a.id}`, on: a.id === app })),
  ];

  /**
   * THE SIDEBAR: the current app's sections, or the studio's pages. Written
   * once and rendered twice, docked from lg up and in the drawer below it, so
   * the two can never drift.
   */
  const sidebar = (
    <nav aria-label={meta ? `${meta.name} sections` : 'Studio'} className="flex flex-col gap-0.5">
      {meta ? (
        <>
          <Link href={`/apps/${meta.id}`} className="mb-4 flex items-center gap-3 px-3">
            <span
              aria-hidden
              className="grid size-10 shrink-0 place-items-center rounded-[11px] text-[15px] font-bold text-white"
              style={{ background: meta.tint }}
            >
              {meta.mark}
            </span>
            <span className="min-w-0">
              <span className="block text-[15px] font-bold text-site-ink">{meta.name}</span>
              <span className="block truncate text-[12px] text-site-ink-3">{meta.pkg}</span>
            </span>
          </Link>
          {sectionsFor(meta.id).map((group, gi) => (
            <div key={group.label || `g${gi}`} className="flex flex-col gap-0.5">
              {group.label && (
                <div className="px-3 pb-1.5 pt-5 text-[12px] font-semibold text-site-ink-3">
                  {group.label}
                </div>
              )}
              {group.items.map((s) =>
                s.href ? (
                  <Link key={s.label} href={s.href} className={item(active(s.href))}>
                    {glyph(GLYPH[s.icon] ?? GLYPH.overview)}
                    <span className="truncate">{s.label}</span>
                  </Link>
                ) : (
                  <span
                    key={s.label}
                    title="Not built yet"
                    className={`${item(false)} cursor-default opacity-50`}
                  >
                    {glyph(GLYPH[s.icon] ?? GLYPH.overview)}
                    <span className="truncate">{s.label}</span>
                  </span>
                ),
              )}
            </div>
          ))}
        </>
      ) : (
        STUDIO_NAV.map((n) => (
          <Link key={n.href} href={n.href} className={item(active(n.href))}>
            {glyph(n.icon)}
            {n.label}
          </Link>
        ))
      )}
    </nav>
  );

  const logo = (
    <Link href="/dashboard" className="flex shrink-0 items-center gap-2.5">
      <span
        aria-hidden
        className="relative size-8 shrink-0 rounded-[9px]"
        style={{
          background: 'conic-gradient(from 210deg at 60% 40%, #6d4ae8, #a04ae8, #e8703a, #6d4ae8)',
        }}
      >
        <span className="absolute inset-[9px] rounded-[3px] bg-site-card" />
      </span>
      <span className="text-[16px] font-bold tracking-tight text-site-ink">Mindberzerk</span>
    </Link>
  );

  return (
    <div
      data-surface="soft"
      className="min-h-[100dvh] bg-site-page font-site-sans text-site-ink-2"
    >
      <header className="sticky top-0 z-40 flex h-[72px] items-center gap-4 border-b border-site-line bg-site-card px-4 sm:px-8">
        <button
          type="button"
          onClick={() => setNavOpen(true)}
          aria-label="Open navigation"
          aria-expanded={navOpen}
          className="flex size-10 items-center justify-center rounded-[10px] text-site-ink-2 transition hover:bg-site-sunk lg:hidden"
        >
          <svg width="18" height="18" viewBox="0 0 16 16" fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" aria-hidden>
            <path d="M2.5 4.5h11M2.5 8h11M2.5 11.5h11" />
          </svg>
        </button>
        {logo}
        <nav aria-label="Places" className="ml-6 hidden h-full items-stretch gap-1 md:flex">
          {places.map((p) => (
            <Link
              key={p.id}
              href={p.href}
              aria-current={p.on ? 'page' : undefined}
              className={`flex items-center px-3.5 text-[14px] font-semibold transition ${
                p.on
                  ? 'text-site-ink shadow-[inset_0_-2px_0_var(--color-site-ink)]'
                  : 'text-site-ink-3 hover:text-site-ink'
              }`}
            >
              {p.label}
            </Link>
          ))}
        </nav>
        <div className="flex-1" />
        <a
          href="/"
          target="_blank"
          rel="noreferrer"
          className="hidden h-10 items-center rounded-full px-4 text-[14px] font-semibold text-site-ink-2 transition hover:bg-site-sunk sm:flex"
        >
          View the site
        </a>
        <ThemeToggle />
        <button
          onClick={out}
          className="h-10 rounded-full border border-site-line px-4 text-[14px] font-semibold text-site-ink transition hover:border-site-ink"
        >
          Sign out
        </button>
      </header>

      {/* Below lg the sidebar is a drawer OVER the content: at phone width
          there is no room to push into. Mounted only while open. */}
      {navOpen && (
        <div className="fixed inset-0 z-50 lg:hidden">
          <button
            type="button"
            aria-label="Close navigation"
            onClick={() => setNavOpen(false)}
            className="absolute inset-0 bg-black/40"
          />
          <div className="absolute inset-y-0 left-0 flex w-[min(86vw,300px)] flex-col gap-5 overflow-y-auto bg-site-card p-4 shadow-2xl">
            {logo}
            <div className="flex flex-col gap-0.5 md:hidden">
              {places.map((p) => (
                <Link key={p.id} href={p.href} className={item(p.on)}>
                  {p.label}
                </Link>
              ))}
            </div>
            {sidebar}
          </div>
        </div>
      )}

      <div className="flex">
        <aside className="sticky top-[72px] hidden h-[calc(100dvh-72px)] w-[256px] shrink-0 overflow-y-auto px-4 py-7 lg:block">
          {sidebar}
        </aside>
        <main className="flex min-w-0 max-w-[1320px] flex-1 flex-col gap-6 px-4 pb-16 pt-8 sm:px-8 lg:px-10">
          {children}
        </main>
      </div>
    </div>
  );
}
