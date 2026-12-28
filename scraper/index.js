import crypto from 'node:crypto';
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import Parser from 'rss-parser';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const SOURCES_PATH = path.join(__dirname, 'sources.json');
const OUTPUT_PATH = path.resolve(__dirname, '..', 'public', 'news.json');
const MAX_ARTICLES = 100;
const DEFAULT_MAX_PER_SOURCE = 12;
const MAX_SUMMARY_LENGTH = 260;
const FETCH_TIMEOUT_MS = 15000;
const USER_AGENT =
  'Mozilla/5.0 (compatible; NabdSportBot/1.0; +https://github.com/nabd-sport)';

const parser = new Parser({
  timeout: FETCH_TIMEOUT_MS,
  headers: {
    'User-Agent': USER_AGENT,
    Accept: 'application/rss+xml, application/xml, text/xml, */*',
  },
  customFields: {
    item: [
      ['media:content', 'mediaContent', { keepArray: true }],
      ['media:thumbnail', 'mediaThumbnail', { keepArray: true }],
      ['media:group', 'mediaGroup'],
      ['content:encoded', 'contentEncoded'],
      ['description', 'rawDescription'],
      ['enclosure', 'enclosureItem'],
      ['image', 'itemImage'],
    ],
  },
});

const CATEGORY_KEYWORDS = [
  {
    category: 'دوري سعودي',
    terms: [
      'دوري روشن',
      'الدوري السعودي',
      'السعودي',
      'السعودية',
      'الهلال',
      'النصر',
      'الاتحاد',
      'الأهلي السعودي',
      'الشباب السعودي',
      'التعاون',
      'القادسية',
      'رونالدو',
      'بنزيما',
      'نيمار',
      'الأخضر',
      'المنتخب السعودي',
      'كأس الملك',
      'السوبر السعودي',
      'خيسوس',
      'بيولي',
      'سالم الدوسري',
      'saudi pro league',
      'al hilal',
      'al nassr',
      'al ittihad',
    ],
  },
  {
    category: 'دوريات أوروبية',
    terms: [
      'دوري أبطال أوروبا',
      'الشامبيونزليج',
      'الدوري الإنجليزي',
      'الدوري الإنكليزي',
      'البريميرليج',
      'الدوري الإسباني',
      'الليجا',
      'الدوري الإيطالي',
      'الدوري الألماني',
      'الدوري الفرنسي',
      'ريال مدريد',
      'برشلونة',
      'ليفربول',
      'مانشستر سيتي',
      'مانشستر يونايتد',
      'أرسنال',
      'تشيلسي',
      'توتنهام',
      'بايرن ميونخ',
      'باريس سان جيرمان',
      'يوفنتوس',
      'ميلان',
      'إنتر ميلان',
      'أتلتيكو مدريد',
      'محمد صلاح',
      'مبابي',
      'هالاند',
      'فينيسيوس',
      'بيلينغهام',
      'premier league',
      'champions league',
      'la liga',
      'serie a',
      'bundesliga',
      'ligue 1',
      'liverpool',
      'arsenal',
      'chelsea',
      'manchester',
      'real madrid',
      'barcelona',
      'tottenham',
      'aston villa',
    ],
  },
  {
    category: 'رياضات أخرى',
    terms: [
      'كرة السلة',
      'التنس',
      'فورمولا',
      'ملاكمة',
      'كرة اليد',
      'الكرة الطائرة',
      'ألعاب القوى',
      'سباق',
      'أولمبياد',
      'فنون القتال',
      'جولف',
      'كرة الطاولة',
      'بطولة العالم',
      'دورة الألعاب',
      'سباحة',
      'nba',
      'ufc',
      'formula 1',
      'f1',
      'tennis',
      'boxing',
      'golf',
      'basketball',
      'olympics',
    ],
  },
  {
    category: 'كرة قدم',
    terms: [
      'كرة قدم',
      'الأهلي',
      'الزمالك',
      'الوداد',
      'الرجاء',
      'الترجي',
      'بيراميدز',
      'منتخب',
      'كأس العالم',
      'كأس أمم',
      'الدوري المصري',
      'الدوري المغربي',
      'الدوري التونسي',
      'مباراة',
      'هدف',
      'مدرب',
      'انتقالات',
      'football',
      'soccer',
      'goal',
      'cup',
      'league',
      'fifa',
      'uefa',
    ],
  },
];

const HTML_ENTITIES = {
  '&amp;': '&',
  '&lt;': '<',
  '&gt;': '>',
  '&quot;': '"',
  '&#39;': "'",
  '&apos;': "'",
  '&nbsp;': ' ',
  '&laquo;': '«',
  '&raquo;': '»',
  '&ndash;': '–',
  '&mdash;': '—',
  '&hellip;': '…',
};

function decodeHtmlEntities(input) {
  if (!input) return '';
  return String(input)
    .replace(/&#(\d+);/g, (_, dec) => {
      const code = Number.parseInt(dec, 10);
      return Number.isFinite(code) ? String.fromCodePoint(code) : '';
    })
    .replace(/&#x([0-9a-fA-F]+);/g, (_, hex) => {
      const code = Number.parseInt(hex, 16);
      return Number.isFinite(code) ? String.fromCodePoint(code) : '';
    })
    .replace(
      /&(amp|lt|gt|quot|#39|apos|nbsp|laquo|raquo|ndash|mdash|hellip);/g,
      (match) => HTML_ENTITIES[match] ?? match,
    );
}

function stripHtml(html) {
  if (!html) return '';
  const withoutScripts = String(html)
    .replace(/<script[\s\S]*?<\/script>/gi, ' ')
    .replace(/<style[\s\S]*?<\/style>/gi, ' ')
    .replace(/<!\[CDATA\[([\s\S]*?)\]\]>/gi, '$1');
  const withoutTags = withoutScripts.replace(/<[^>]+>/g, ' ');
  return decodeHtmlEntities(withoutTags).replace(/\s+/g, ' ').trim();
}

function cleanSourceSuffix(title, source) {
  if (!source.stripSourceSuffix) return title;
  const parts = title.split(/\s+[-|–—]\s+/);
  if (parts.length > 1) {
    const last = parts[parts.length - 1].trim();
    if (last.length <= 28) {
      parts.pop();
      return parts.join(' - ').trim();
    }
  }
  return title;
}

function truncateText(text, maxLength) {
  if (!text || text.length <= maxLength) return text;
  const sliced = text.slice(0, maxLength);
  const lastSpace = sliced.lastIndexOf(' ');
  const clean = lastSpace > maxLength * 0.6 ? sliced.slice(0, lastSpace) : sliced;
  return `${clean.trim()}…`;
}

function normalizeUrl(rawUrl) {
  if (!rawUrl || typeof rawUrl !== 'string') return '';
  const trimmed = rawUrl.trim();
  try {
    const url = new URL(trimmed);
    const trackingParams = [
      'utm_source',
      'utm_medium',
      'utm_campaign',
      'utm_term',
      'utm_content',
      'at_medium',
      'at_campaign',
      'maca',
      'fbclid',
      'gclid',
      'ref',
      'ns_mchannel',
      'ns_source',
      'ns_campaign',
      'ns_linkname',
      'ns_fee',
      'oc',
    ];
    for (const param of trackingParams) {
      url.searchParams.delete(param);
    }
    url.hash = '';
    if (url.pathname.length > 1 && url.pathname.endsWith('/')) {
      url.pathname = url.pathname.slice(0, -1);
    }
    return url.toString();
  } catch {
    return trimmed;
  }
}

function upgradeImageResolution(urlString) {
  return urlString
    .replace(
      /^(https:\/\/ichef\.bbci\.co\.uk\/ace\/standard\/)240(\/.*)$/i,
      '$1800$2',
    )
    .replace(/^http:\/\//i, 'https://');
}

function sanitizeImageUrl(candidate, baseUrl) {
  if (!candidate || typeof candidate !== 'string') return '';
  let value = decodeHtmlEntities(candidate).trim();
  if (!value || value.startsWith('data:')) return '';
  if (value.startsWith('//')) {
    value = `https:${value}`;
  }
  try {
    const resolved = baseUrl ? new URL(value, baseUrl) : new URL(value);
    if (resolved.protocol !== 'http:' && resolved.protocol !== 'https:') {
      return '';
    }
    const lower = resolved.pathname.toLowerCase();
    if (
      lower.includes('pixel') ||
      lower.includes('tracking') ||
      lower.includes('beacon') ||
      lower.includes('1x1')
    ) {
      return '';
    }
    return upgradeImageResolution(resolved.toString());
  } catch {
    return '';
  }
}

function extractUrlFromMediaNode(node) {
  if (!node) return '';
  if (typeof node === 'string') return node;
  if (Array.isArray(node)) {
    for (const entry of node) {
      const found = extractUrlFromMediaNode(entry);
      if (found) return found;
    }
    return '';
  }
  if (typeof node === 'object') {
    const attrs = node.$ ?? {};
    const type = String(attrs.type ?? node.type ?? '').toLowerCase();
    if (type && !type.startsWith('image/') && type !== 'application/octet-stream') {
      return '';
    }
    return attrs.url || node.url || attrs.href || node.href || '';
  }
  return '';
}

function extractImageUrl(item, articleUrl) {
  const candidates = [];

  if (item.enclosure?.url) {
    const encType = String(item.enclosure.type ?? '').toLowerCase();
    if (!encType || encType.startsWith('image/')) {
      candidates.push(item.enclosure.url);
    }
  }
  if (item.enclosureItem?.$?.url) {
    const encType = String(item.enclosureItem.$.type ?? '').toLowerCase();
    if (!encType || encType.startsWith('image/')) {
      candidates.push(item.enclosureItem.$.url);
    }
  }

  candidates.push(extractUrlFromMediaNode(item.mediaContent));
  candidates.push(extractUrlFromMediaNode(item.mediaThumbnail));

  if (item.mediaGroup) {
    candidates.push(extractUrlFromMediaNode(item.mediaGroup['media:content']));
    candidates.push(extractUrlFromMediaNode(item.mediaGroup['media:thumbnail']));
  }

  if (item.itemImage) {
    candidates.push(extractUrlFromMediaNode(item.itemImage));
  }

  const htmlSources = [item.contentEncoded, item.content, item.rawDescription, item.summary];
  for (const html of htmlSources) {
    if (!html || typeof html !== 'string') continue;
    const imgMatch = html.match(/<img[^>]+(?:src|data-src)=["']([^"']+)["']/i);
    if (imgMatch?.[1]) {
      candidates.push(imgMatch[1]);
    }
    const ogMatch = html.match(/https?:\/\/[^\s"'<>]+\.(?:jpe?g|png|webp)(?:\?[^\s"'<>]*)?/i);
    if (ogMatch?.[0]) {
      candidates.push(ogMatch[0]);
    }
  }

  for (const candidate of candidates) {
    const clean = sanitizeImageUrl(candidate, articleUrl);
    if (clean) return clean;
  }
  return '';
}

function normalizeTitleForDedup(title) {
  return title
    .toLowerCase()
    .replace(/[\u064B-\u065F\u0670]/g, '')
    .replace(/[إأآا]/g, 'ا')
    .replace(/ى/g, 'ي')
    .replace(/ة/g, 'ه')
    .replace(/[^\p{L}\p{N}\s]/gu, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function isSummaryRedundant(title, summary) {
  if (!summary) return true;
  const normTitle = normalizeTitleForDedup(title);
  const normSummary = normalizeTitleForDedup(summary);
  if (!normSummary || normSummary === normTitle) return true;
  if (normSummary.length <= normTitle.length + 20 && normSummary.includes(normTitle)) {
    return true;
  }
  return false;
}

function inferCategory(title, summary, defaultCategory) {
  const haystack = `${title} ${summary}`.toLowerCase();
  for (const entry of CATEGORY_KEYWORDS) {
    for (const term of entry.terms) {
      if (haystack.includes(term.toLowerCase())) {
        return entry.category;
      }
    }
  }
  return defaultCategory || 'كرة قدم';
}

function parsePublishedAt(item) {
  const rawDate = item.isoDate || item.pubDate || item.published || item.updated;
  if (!rawDate) return new Date().toISOString();
  const parsed = new Date(rawDate);
  if (Number.isNaN(parsed.getTime())) return new Date().toISOString();
  const nowMs = Date.now();
  const maxFutureMs = nowMs + 1000 * 60 * 60 * 2;
  return parsed.getTime() > maxFutureMs
    ? new Date(nowMs).toISOString()
    : parsed.toISOString();
}

function buildArticleId(normalizedUrl, normalizedTitle) {
  const seed = normalizedUrl || normalizedTitle;
  return crypto.createHash('sha1').update(seed).digest('hex').slice(0, 16);
}

async function fetchFeed(source) {
  const response = await fetch(source.url, {
    headers: {
      'User-Agent': USER_AGENT,
      Accept: 'application/rss+xml, application/xml, text/xml, */*',
    },
    signal: AbortSignal.timeout(FETCH_TIMEOUT_MS),
  });
  if (!response.ok) {
    throw new Error(`HTTP ${response.status} ${response.statusText}`);
  }
  const xml = await response.text();
  return parser.parseString(xml);
}

async function fetchSourceArticles(source) {
  try {
    const feed = await fetchFeed(source);
    const items = Array.isArray(feed.items) ? feed.items : [];
    const results = [];

    for (const item of items) {
      const rawTitle = stripHtml(item.title ?? '');
      const title = cleanSourceSuffix(rawTitle, source);
      const articleUrl = normalizeUrl(item.link ?? item.guid ?? '');
      if (!title || !articleUrl) continue;

      const rawSummary =
        item.contentSnippet || item.summary || item.rawDescription || item.content || '';
      const cleanSummary = truncateText(stripHtml(rawSummary), MAX_SUMMARY_LENGTH);
      const summary = isSummaryRedundant(title, cleanSummary)
        ? `تابع تفاصيل هذا الخبر وتغطية أبرز الكواليس مباشرة من موقع ${source.name}.`
        : cleanSummary;

      const imageUrl = extractImageUrl(item, articleUrl);
      const publishedAt = parsePublishedAt(item);
      const category = inferCategory(title, summary, source.category);
      const id = buildArticleId(articleUrl, normalizeTitleForDedup(title));

      results.push({
        id,
        title,
        summary,
        imageUrl,
        articleUrl,
        sourceName: source.name,
        category,
        publishedAt,
      });
    }

    console.log(`[OK] ${source.name}: fetched ${results.length} articles`);
    return { source, articles: results };
  } catch (error) {
    console.warn(`[WARN] ${source.name} (${source.url}): ${error.message}`);
    return { source, articles: [] };
  }
}

function deduplicateBalanceAndSort(sourceBuckets) {
  const seenUrls = new Set();
  const seenTitles = new Set();
  const selected = [];

  for (const bucket of sourceBuckets) {
    const limit = Number.isInteger(bucket.source.maxItems)
      ? bucket.source.maxItems
      : DEFAULT_MAX_PER_SOURCE;

    const sortedBucket = [...bucket.articles].sort(
      (a, b) => new Date(b.publishedAt).getTime() - new Date(a.publishedAt).getTime(),
    );

    let countForSource = 0;
    for (const article of sortedBucket) {
      const urlKey = normalizeUrl(article.articleUrl).toLowerCase();
      const titleKey = normalizeTitleForDedup(article.title);
      if (!urlKey || !titleKey) continue;
      if (seenUrls.has(urlKey) || seenTitles.has(titleKey)) continue;

      seenUrls.add(urlKey);
      seenTitles.add(titleKey);
      selected.push(article);
      countForSource += 1;

      if (countForSource >= limit) break;
    }
  }

  return selected
    .sort((a, b) => new Date(b.publishedAt).getTime() - new Date(a.publishedAt).getTime())
    .slice(0, MAX_ARTICLES);
}

async function main() {
  const rawSources = await fs.readFile(SOURCES_PATH, 'utf8');
  const sources = JSON.parse(rawSources).filter((src) => src.enabled !== false);

  if (sources.length === 0) {
    throw new Error('No enabled RSS sources found in sources.json');
  }

  const buckets = await Promise.all(sources.map((src) => fetchSourceArticles(src)));
  const finalArticles = deduplicateBalanceAndSort(buckets);

  if (finalArticles.length === 0) {
    console.error('[ERROR] No articles fetched from any source. Keeping existing output untouched.');
    process.exitCode = 1;
    return;
  }

  await fs.mkdir(path.dirname(OUTPUT_PATH), { recursive: true });
  await fs.writeFile(OUTPUT_PATH, `${JSON.stringify(finalArticles, null, 2)}\n`, 'utf8');
  console.log(
    `[DONE] Saved ${finalArticles.length} balanced & deduplicated sports articles to ${OUTPUT_PATH}`,
  );
}

main().catch((error) => {
  console.error('[FATAL]', error);
  process.exitCode = 1;
});
