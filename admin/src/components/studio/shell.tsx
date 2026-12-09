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
  // A sparkle over a rounded plate: a generated icon look.
  styles: (
    <>
      <rect x="2.5" y="4.5" width="9" height="9" rx="2.5" />
      <path d="M12.5 1.8l.6 1.6 1.6.6-1.6.6-.6 1.6-.6-1.6-1.6-.6 1.6-.6z" />
    </>
  ),
  // A phone's top row: a clock stroke and a battery.
  status: (
    <>
      <path d="M2 4.5h12" />
      <path d="M3 8h3" />
      <rect x="9" y="6.8" width="4" height="2.4" rx="0.8" />
      <rect x="2.5" y="10.5" width="11" height="3.5" rx="1" />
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
              // Studio styles and the monthly drops signed beside the index.
              { label: 'Styles', href: `/apps/${app}/styles`, icon: 'styles' },
              // Status bar packs: stickers, battery, background, icons, clock.
              { label: 'Status bar', href: `/apps/${app}/status`, icon: 'status' },
              // Per-phone wording of the permission guides.
              { label: 'Phone guides', href: `/apps/${app}/phone-guides`, icon: 'learn' },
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
   * THE RAIL'S WIDTH: icons only, or icons with names. Remembered per browser.
   * Starts narrow on the server and on first paint, then takes the stored
   * choice, so hydration never disagrees with the markup.
   */
  const [wide, setWide] = React.useState(false);
  React.useEffect(() => {
    try {
      setWide(localStorage.getItem('mb-rail') === 'wide');
    } catch {
      // No storage (private mode): stays narrow.
    }
  }, []);
  const toggleWide = () =>
    setWide((w) => {
      try {
        localStorage.setItem('mb-rail', w ? 'narrow' : 'wide');
      } catch {
        // The toggle still works for this visit.
      }
      return !w;
    });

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
   * THE PLACES: the studio, then one dot per managed app. They head the rail
   * and the drawer, so which app a page belongs to is visible from colour.
   */
  const places = [
    { id: 'studio', label: 'Studio', href: '/dashboard', on: !app, tint: null as string | null },
    ...MANAGED.map((a) => ({
      id: a.id,
      label: a.name,
      href: `/apps/${a.id}`,
      on: a.id === app,
      tint: appMeta(a.id)?.tint ?? null,
    })),
  ];

  /** Flat list of this page's destinations, the rail's icons. */
  const destinations: Section[] = meta
    ? sectionsFor(meta.id).flatMap((g) => g.items)
    : STUDIO_NAV.map((n) => ({ label: n.label, href: n.href, icon: '' }));
  const studioIcon = (href?: string) => STUDIO_NAV.find((n) => n.href === href)?.icon;

  /**
   * THE DRAWER below lg: the same destinations with their names, grouped as
   * before. Written once so the rail and the drawer cannot drift.
   */
  const drawer = (
    <nav aria-label={meta ? `${meta.name} sections` : 'Studio'} className="flex flex-col gap-0.5">
      {meta
        ? sectionsFor(meta.id).map((group, gi) => (
            <div key={group.label || `g${gi}`} className="flex flex-col gap-0.5">
              {group.label && (
                <div className="px-3 pb-1.5 pt-5 text-[11px] font-semibold uppercase tracking-[0.09em] text-site-ink-3">
                  {group.label}
                </div>
              )}
              {group.items.map((s) =>
                s.href ? (
                  <Link key={s.label} href={s.href} className={item(active(s.href))}>
                    {glyph(GLYPH[s.icon] ?? GLYPH.overview)}
                    <span className="truncate">{s.label}</span>
                  </Link>
                ) : null,
              )}
            </div>
          ))
        : STUDIO_NAV.map((n) => (
            <Link key={n.href} href={n.href} className={item(active(n.href))}>
              {glyph(n.icon)}
              {n.label}
            </Link>
          ))}
    </nav>
  );

  /**
   * One rail button, 44 px tall. Narrow: the icon, its name on hover and
   * focus. Wide: the icon and its name side by side.
   */
  const railLink = (key: string, href: string, label: string, on: boolean, icon: React.ReactNode) => (
    <Link
      key={key}
      href={href}
      aria-label={wide ? undefined : label}
      aria-current={on ? 'page' : undefined}
      className={`group relative flex h-11 shrink-0 items-center rounded-[12px] transition ${
        wide ? 'w-full gap-3 px-3.5' : 'w-11 justify-center'
      } ${on ? 'bg-site-sunk text-site-ink' : 'text-site-ink-3 hover:bg-site-sunk/70 hover:text-site-ink'}`}
    >
      {icon}
      {wide ? (
        <span className="truncate text-[14px] font-medium">{label}</span>
      ) : (
        <span className="pointer-events-none absolute left-[calc(100%+10px)] top-1/2 z-50 -translate-y-1/2 whitespace-nowrap rounded-[8px] bg-site-solid px-2.5 py-1 text-[12px] font-semibold text-site-solid-ink opacity-0 transition group-hover:opacity-100 group-focus-visible:opacity-100">
          {label}
        </span>
      )}
    </Link>
  );

  const mark = (
    <span
      aria-hidden
      className="relative size-9 shrink-0 rounded-[11px]"
      style={{ background: 'conic-gradient(from 210deg at 60% 40%, #6d4ae8, #a04ae8, #e8703a, #6d4ae8)' }}
    >
      <span className="absolute inset-[10px] rounded-[3px] bg-site-page" />
    </span>
  );

  const iconButton =
    'grid size-10 shrink-0 place-items-center rounded-full text-site-ink-3 transition hover:bg-site-sunk hover:text-site-ink';

  return (
    <div data-surface="soft" className="min-h-[100dvh] bg-site-page font-site-sans text-site-ink-2">
      {/* THE TOP BAR: the studio and one tab per app, the place a page belongs
          to underlined. Site, theme and sign out on the right. Translucent, so
          the page reads under it as it scrolls. */}
      <header className="sticky top-0 z-40 flex h-16 items-center gap-2 border-b border-site-line bg-site-page/85 px-3 backdrop-blur-xl sm:px-6">
        <button
          type="button"
          onClick={() => setNavOpen(true)}
          aria-label="Open navigation"
          aria-expanded={navOpen}
          className={`${iconButton} lg:hidden`}
        >
          <svg width="18" height="18" viewBox="0 0 16 16" fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" aria-hidden>
            <path d="M2.5 4.5h11M2.5 8h11M2.5 11.5h11" />
          </svg>
        </button>
        <Link href="/dashboard" aria-label="Mindberzerk studio" className="flex shrink-0 items-center gap-2.5 pr-2">
          {mark}
          <span className="hidden text-[15px] font-bold tracking-tight text-site-ink sm:inline">Mindberzerk</span>
        </Link>
        <nav aria-label="Apps" className="ml-2 flex h-full min-w-0 items-stretch overflow-x-auto">
          {places.map((p) => (
            <Link
              key={p.id}
              href={p.href}
              aria-current={p.on ? 'page' : undefined}
              className={`flex shrink-0 items-center gap-2 px-3 text-[14px] font-semibold transition ${
                p.on
                  ? 'text-site-ink shadow-[inset_0_-2px_0_var(--color-site-ink)]'
                  : 'text-site-ink-3 hover:text-site-ink'
              }`}
            >
              {p.tint && <span aria-hidden className="size-2 rounded-full" style={{ background: p.tint }} />}
              {p.label}
            </Link>
          ))}
        </nav>
        <span className="flex-1" />
        <a href="/" target="_blank" rel="noreferrer" aria-label="View the site" title="View the site" className={`${iconButton} hidden sm:grid`}>
          {glyph(
            <>
              <path d="M9 2.5h4.5V7M13.5 2.5 7.5 8.5" />
              <path d="M12 9.5v3a1 1 0 0 1-1 1H3.5a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1h3" />
            </>,
          )}
        </a>
        <ThemeToggle className={iconButton} />
        <button type="button" onClick={out} aria-label="Sign out" title="Sign out" className={iconButton}>
          {glyph(<path d="M10 2.5h2.5a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H10M7 11l3-3-3-3M10 8H2.5" />)}
        </button>
      </header>

      {navOpen && (
        <div className="fixed inset-0 z-50 lg:hidden">
          <button
            type="button"
            aria-label="Close navigation"
            onClick={() => setNavOpen(false)}
            className="absolute inset-0 bg-black/50"
          />
          <div className="absolute inset-y-0 left-0 flex w-[min(86vw,300px)] flex-col gap-4 overflow-y-auto bg-site-page p-4 shadow-2xl">
            {meta && (
              <div className="flex items-center gap-3 px-3 pt-1">
                <span aria-hidden className="size-3 rounded-full" style={{ background: meta.tint }} />
                <span className="text-[15px] font-bold text-site-ink">{meta.name}</span>
              </div>
            )}
            {drawer}
          </div>
        </div>
      )}

      <div className="lg:flex">
        {/* THE RAIL, lg and up: only this app's pages, a name on hover. Sticks
            under the top bar and scrolls on its own when it is long. */}
        <aside
          aria-label={meta ? `${meta.name} pages` : 'Studio pages'}
          className={`sticky top-16 hidden h-[calc(100dvh-64px)] shrink-0 flex-col gap-1.5 overflow-y-auto border-r border-site-line py-5 transition-[width] duration-200 lg:flex ${
            wide ? 'w-[232px] items-stretch px-3' : 'w-[72px] items-center'
          }`}
        >
          {destinations.map((d) =>
            d.href
              ? railLink(
                  `d-${d.label}`,
                  d.href,
                  d.label,
                  active(d.href),
                  glyph(meta ? (GLYPH[d.icon] ?? GLYPH.overview) : studioIcon(d.href)),
                )
              : null,
          )}
          <span className="flex-1" />
          <button
            type="button"
            onClick={toggleWide}
            aria-label={wide ? 'Collapse the side panel' : 'Expand the side panel'}
            aria-expanded={wide}
            className={`flex h-11 shrink-0 items-center rounded-[12px] text-site-ink-3 transition hover:bg-site-sunk hover:text-site-ink ${
              wide ? 'w-full gap-3 px-3.5' : 'w-11 justify-center'
            }`}
          >
            {glyph(
              <>
                <rect x="2" y="2.5" width="12" height="11" rx="2" />
                <path d={wide ? 'M6 2.5v11M10.5 6 8.5 8l2 2' : 'M6 2.5v11M9 6l2 2-2 2'} />
              </>,
            )}
            {wide && <span className="text-[14px] font-medium">Collapse</span>}
          </button>
        </aside>

        <main className="mx-auto flex w-full min-w-0 max-w-[1240px] flex-1 flex-col gap-12 px-5 pb-20 pt-8 sm:px-10 lg:px-14 lg:pt-12">
          {children}
        </main>
      </div>
    </div>
  );
}
