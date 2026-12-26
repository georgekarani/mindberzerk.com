/**
 * ACCOUNT AND DATA DELETION, one entry per app that has accounts.
 *
 * Google Play's Data safety form links straight to these pages, and a reviewer
 * checks three things on each: the app or developer name exactly as on the
 * store listing, the steps to ask for deletion, and what is deleted or kept
 * with the retention period. Keep all three when editing.
 *
 * NO IMPORTS HERE. proxy.ts reads DELETION_PATHS on every request, so this
 * file stays plain data.
 */
export interface DeletionInfo {
  slug: string;
  /** Exactly as on Google Play. */
  name: string;
  email: string;
  /** Where to find the account detail we ask for in the email. */
  identify: string;
  deleted: string[];
  kept: string[];
  /** Data that can go while the account stays open. */
  partial: string;
  /** The app's own page, when it lives on another domain. */
  own?: string;
}

const STUDIO_EMAIL = 'info@mindberzerk.com';
const PAYMENTS = 'Payment records, for up to 7 years, where tax and accounting rules require them.';

export const DELETION: DeletionInfo[] = [
  {
    slug: 'kaaga',
    name: 'Kaaga Water Project',
    email: STUDIO_EMAIL,
    identify: 'the phone number or email you sign in with, and the name of your water project',
    deleted: [
      'Your sign-in and app profile, including your name, phone number and email',
      'The link between you and your water project in the app',
      'Your notifications and inbox',
    ],
    kept: [
      'Your water project\'s own records, for up to 7 years: its member register, bills, contributions, receipts and ledger.',
    ],
    partial: 'your phone number, profile details or notifications',
  },
  {
    slug: 'culicars',
    name: 'Culicars',
    email: 'support@culicars.com',
    identify: 'the email you signed up with',
    deleted: [
      'Your account and profile, including your name, email and phone number',
      'Your garage, vehicle photos and saved reports',
      'Your credits, notifications and device tokens',
      'Your name and contact details on anything you contributed',
    ],
    kept: [
      'Payment records, for 7 years, as Kenyan tax law requires.',
      'Vehicle search logs, for 12 months for fraud prevention, then deleted or made anonymous.',
      'Approved community alerts, without your personal details.',
    ],
    partial: 'a vehicle, a photo, a contribution or your phone number',
    own: 'https://culicars.com/delete-account',
  },
  {
    slug: 'trystdate',
    name: 'TrystDate : Easy Meets Elegant',
    email: STUDIO_EMAIL,
    identify: 'the email or username on your TrystDate account',
    deleted: [
      'Your account and profile, including your name, email, date of birth and bio',
      'Your photos and videos',
      'Your likes, matches and messages',
      'Your location and device details',
    ],
    kept: [PAYMENTS],
    partial: 'a photo, a video, a conversation or your location',
  },
  {
    slug: 'trystme',
    name: 'TrystMe - Connect & Stream',
    email: STUDIO_EMAIL,
    identify: 'the email or username on your TrystMe account',
    deleted: [
      'Your account and profile, including your name, email and bio',
      'Your photos, videos and streams',
      'Your follows, likes, comments and messages',
      'Your location and device details',
    ],
    kept: [PAYMENTS],
    partial: 'a photo, a video, a comment or a conversation',
  },
  {
    slug: 'wob',
    name: 'W.O.B : Short Stories & Blogs.',
    email: STUDIO_EMAIL,
    identify: 'the email you signed up with',
    deleted: [
      'Your account and profile, including your name and email',
      'Your saved stories, comments and reading activity',
      'Your notification settings and device details',
    ],
    kept: ['Nothing that identifies you.'],
    partial: 'your comments, saved stories or reading activity',
  },
];

/** mindberzerk.com/<app>/delete-account */
export function deletionPath(slug: string): string {
  return `/${slug}/delete-account`;
}

/** Exact paths, for the proxy's public allowlist. */
export const DELETION_PATHS = [
  '/delete-account',
  ...DELETION.map((d) => deletionPath(d.slug)),
];

/** The first addresses these pages had. proxy.ts redirects them. */
export const DELETION_MOVED: [string, string][] = DELETION.map((d) => [
  `/delete-account/${d.slug}`,
  deletionPath(d.slug),
]);
