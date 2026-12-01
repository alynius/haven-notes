// Facts about each notes app named on the alternatives pages and /no-ai-notes-app/, kept in one
// place so every page says the same thing. Each value was checked on CHECKED against the app's own
// site, help pages, pricing page or US App Store listing (and Haven's against its 1.1.1 code).
// Re-check them at each content refresh (ops/refresh.json); prices change (Bear's did on 24 Nov 2026).

export const CHECKED = { iso: '2026-12-01', text: '1 December 2026' } as const;

export type FactKey =
  | 'price'
  | 'storage'
  | 'links'
  | 'encryption'
  | 'ai'
  | 'platforms'
  | 'offline'
  | 'databases'
  | 'markdown';

export const FACT_LABELS: Record<FactKey, string> = {
  price: 'Price',
  storage: 'Where notes live',
  links: 'Links',
  encryption: 'Encryption',
  ai: 'Built-in AI',
  platforms: 'Runs on',
  offline: 'Offline',
  databases: 'Databases',
  markdown: 'Markdown',
};

export interface AppEntry {
  name: string;
  site: string;
  facts: Partial<Record<FactKey, string>>;
}

export const APPS = {
  haven: {
    name: 'Haven Notes',
    site: 'https://apps.apple.com/app/id6761369750',
    facts: {
      price: 'Free; Pro $1.99 a month or $19.99 a year',
      storage: "In the app's own database on your device",
      links: '[[Wiki links]], backlinks and a graph',
      encryption: 'End to end before sync (Pro); Face ID or Touch ID lock (free)',
      ai: 'None',
      platforms: 'iPhone, iPad, Mac',
      offline: 'Everything, always: notes never leave the device unless you set up sync',
      databases: 'None',
      markdown: 'Written and kept as Markdown; imports Markdown files',
    },
  },
  obsidian: {
    name: 'Obsidian',
    site: 'https://obsidian.md/',
    facts: {
      price: 'Free; Sync $4 a month billed yearly, or $5 monthly',
      storage: 'Markdown files in a folder (a vault) on your device',
      links: '[[Wiki links]], backlinks and a graph',
      encryption: 'End to end with Obsidian Sync',
      ai: 'None built in',
      platforms: 'iPhone, iPad, Android, Mac, Windows, Linux',
      offline: 'Everything: notes are files on the device',
      databases: 'Bases: table, list, cards, kanban and map views',
      markdown: 'Plain Markdown files',
    },
  },
  bear: {
    name: 'Bear',
    site: 'https://bear.app/',
    facts: {
      price: 'Free; Pro $3.99 a month or $39.99 a year (since 24 November 2026)',
      storage: "Bear's own database, synced by iCloud with Pro",
      links: '[[Wiki links]], backlinks and nested tags',
      encryption:
        'Single notes you encrypt (Pro); iCloud end to end only with Advanced Data Protection, and titles and tags stay unencrypted',
      ai: 'None built in; an optional Claude connector and MCP server on the Mac',
      platforms: 'iPhone, iPad, Mac, and Bear Web with Pro',
      markdown: 'Written in Markdown; exports Markdown and more',
    },
  },
  iawriter: {
    name: 'iA Writer',
    site: 'https://ia.net/writer',
    facts: {
      price: 'One-time purchase per platform, no subscription',
      storage: 'Markdown files in iCloud Drive, Dropbox, Google Drive, OneDrive or a folder on the device',
      links: '[[Wiki links]]; no backlinks yet',
      encryption: 'None',
      ai: 'No chatbot; it marks text written by AI',
      platforms: 'iPhone, iPad, Mac, Windows, Android',
      markdown: 'Plain Markdown files',
    },
  },
  noteplan: {
    name: 'NotePlan',
    site: 'https://noteplan.co/',
    facts: {
      price: '$12 a month or $99 a year, no free plan',
      storage: 'Markdown files, synced by iCloud',
      links: '[[Wiki links]] and backlinks',
      encryption: 'Not end to end',
      ai: 'A built-in assistant that uses OpenAI, which you can switch off',
      platforms: 'iPhone, iPad, Mac, web',
      markdown: 'Plain Markdown files',
    },
  },
  notesnook: {
    name: 'Notesnook',
    site: 'https://notesnook.com/',
    facts: {
      price: 'Free plan; paid plans from $1.99 a month or $19.99 a year',
      storage: 'On your device first, synced encrypted to Notesnook or a server you host',
      links: 'Note links, with backlinks under “Referenced in”',
      encryption: 'Always end to end; open source',
      ai: 'None',
      platforms: 'iPhone, iPad, Android, Mac, Windows, Linux, web',
      offline: 'Notes save on the device first; offline attachments need a paid plan',
      databases: 'None; tables inside notes',
      markdown: 'A rich text editor that exports Markdown',
    },
  },
  applenotes: {
    name: 'Apple Notes',
    site: 'https://support.apple.com/guide/notes/welcome/mac',
    facts: {
      price: 'Free',
      storage: 'On your device (“On My iPhone”) or in iCloud',
      links: 'Links between notes; no backlinks',
      encryption: 'Locked notes end to end; all iCloud notes only with Advanced Data Protection',
      ai: 'Apple Intelligence Writing Tools and summaries, on devices that support them',
      platforms: 'iPhone, iPad, Mac, iCloud.com',
      offline: 'Notes kept “On My iPhone” never leave the device',
      databases: 'None; simple tables',
      markdown: 'Exports a note as Markdown; imported Markdown becomes rich text',
    },
  },
  anytype: {
    name: 'Anytype',
    site: 'https://anytype.io/',
    facts: {
      price: 'Free; paid plans from $4 a month billed yearly',
      storage: 'On your devices first, synced end to end encrypted',
      encryption: 'End to end',
      ai: 'None yet',
      platforms: 'iPhone, Android and desktop',
      offline: 'Works without a connection; you can even create the account offline',
      databases: 'Sets and collections with grid, kanban, calendar and gallery views',
    },
  },
  affine: {
    name: 'AFFiNE',
    site: 'https://affine.pro/',
    facts: {
      price: 'Free; Pro from $6.75 a month billed yearly; AI is a paid add-on',
      storage: 'On your computer in the desktop app; cloud optional',
      encryption: 'Not end to end yet',
      platforms: 'Mac, Windows, Linux, iPhone, Android',
      offline: 'The desktop app works offline with no account',
      databases: 'Table and kanban views',
    },
  },
  craft: {
    name: 'Craft',
    site: 'https://www.craft.do/',
    facts: {
      price: 'Free up to 1,500 blocks; Plus $9.99 a month or $95.99 a year',
      storage: "Craft's cloud; Mac, iPhone and iPad keep every document on the device",
      links: 'Links and backlinks',
      encryption: 'Not end to end',
      ai: 'A built-in assistant, with on-device models',
      platforms: 'iPhone, iPad, Mac, Windows, Android, web',
      offline: 'Full on Mac, iPhone and iPad; only opened documents elsewhere',
      databases: 'Collections with table, gallery and kanban views',
    },
  },
  upnote: {
    name: 'UpNote',
    site: 'https://getupnote.com/',
    facts: {
      price: 'Free up to 50 notes; $1.99 a month or $39.99 once for life',
      storage: "UpNote's cloud (Google Firebase)",
      links: '[[Wiki links]] and backlinks',
      encryption: 'Not end to end',
      ai: 'None',
      platforms: 'iPhone, iPad, Android, Mac, Windows, Linux',
    },
  },
  ulysses: {
    name: 'Ulysses',
    site: 'https://ulysses.app/',
    facts: {
      price: '$5.99 a month or $39.99 a year',
      storage: 'Its own library in iCloud, or folders of Markdown files you add',
      encryption: 'Not end to end',
      ai: "None of its own; Apple's Writing Tools, which you can turn off",
      platforms: 'iPhone, iPad, Mac',
    },
  },
  standardnotes: {
    name: 'Standard Notes',
    site: 'https://standardnotes.com/',
    facts: {
      price: 'Free for plain-text notes; paid plans from $90 a year',
      storage: 'Encrypted on your devices and its servers, or a server you host',
      encryption: 'End to end on every plan',
      ai: 'None',
      platforms: 'iPhone, iPad, Android, Mac, Windows, Linux, web',
    },
  },
} satisfies Record<string, AppEntry>;

export type AppId = keyof typeof APPS;

/** The facts for one app, in the order asked for, skipping any the app has no entry for. */
export function factsFor(id: AppId, keys: FactKey[]): { label: string; value: string }[] {
  const facts: Partial<Record<FactKey, string>> = APPS[id].facts;
  return keys.flatMap((k) => {
    const value = facts[k];
    return value ? [{ label: FACT_LABELS[k], value }] : [];
  });
}
