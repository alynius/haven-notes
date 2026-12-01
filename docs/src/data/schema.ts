// JSON-LD for guide and article pages, so every one carries the same Article fields (headline,
// image, dates, author, publisher) and a breadcrumb that matches the visible one.

const SITE = 'https://havennotes.app';

export interface ArticleInput {
  url: string;
  headline: string;
  description: string;
  published: string; // YYYY-MM-DD
  modified?: string; // YYYY-MM-DD; only when the content changed
}

export function articleSchema(a: ArticleInput): Record<string, unknown> {
  return {
    '@type': 'Article',
    '@id': `${a.url}#article`,
    headline: a.headline,
    description: a.description,
    url: a.url,
    mainEntityOfPage: a.url,
    // Google recommends an image on every Article; this is the page's og:image (BaseLayout's default).
    image: { '@type': 'ImageObject', url: `${SITE}/og-image.png`, width: 1200, height: 630 },
    inLanguage: 'en',
    datePublished: a.published,
    dateModified: a.modified ?? a.published,
    author: { '@id': `${SITE}/about/#david-petersson` },
    publisher: { '@id': `${SITE}/#organization` },
    isPartOf: { '@id': `${SITE}/#website` },
  };
}

/** Home, then each crumb, then the page itself. */
export function breadcrumbSchema(crumbs: { name: string; url: string }[]): Record<string, unknown> {
  const all = [{ name: 'Home', url: `${SITE}/` }, ...crumbs];
  return {
    '@type': 'BreadcrumbList',
    itemListElement: all.map((c, i) => ({ '@type': 'ListItem', position: i + 1, name: c.name, item: c.url })),
  };
}
