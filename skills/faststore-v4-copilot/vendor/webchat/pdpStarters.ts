// The product page, as the Shopping Assistant reads it: the suggested questions
// above the launcher ("conversation starters", `get_pdp_starters`) and the text
// context every message carries while the visitor is on that page. Mirrors how
// @weni/webchat-service and the official widget build both, so the platform
// answers with the same questions and knows which product "it" is.
import type { PdpStartersData } from './wwcClient';
import { getVtexAccount, storeApi } from './vtexFields';

/** The widget shows at most three. */
export const MAX_STARTERS = 3;

/** Catalog properties that describe the listing, not the product. */
const SKIPPED_PROPERTIES = new Set([
  'sellerId',
  'commercialConditionId',
  'cluster_highlights',
  'allSpecifications',
  'allSpecificationsGroups',
]);

/** A VTEX product page path ends in `/<slug>/p`, also under a rootPath (/eletro). */
export function isProductPage(pathname: string = window.location.pathname): boolean {
  return /\/[^/]+\/p\/?$/.test(pathname);
}

function slugOf(pathname: string): string | null {
  const parts = pathname.split('/').filter(Boolean);
  const index = parts.lastIndexOf('p');
  return index >= 1 ? decodeURIComponent(parts[index - 1]) : null;
}

interface CatalogItem {
  itemId?: string;
  name?: string;
  nameComplete?: string;
  /** Intelligent Search: `{ name, values }`. Legacy catalog: names only, values on the item. */
  variations?: Array<string | { name?: string; values?: string[] }>;
  sellers?: Array<{ commertialOffer?: { Price?: number; AvailableQuantity?: number } }>;
  [key: string]: unknown;
}

interface CatalogProduct {
  productId?: string;
  linkText?: string;
  productName?: string;
  description?: string;
  brand?: string;
  properties?: Array<{ name?: string; values?: string[] }>;
  items?: CatalogItem[];
}

export interface StartersProduct {
  /** What `get_pdp_starters` sends. */
  request: PdpStartersData;
  /** The `context` each message carries while the visitor is on this page. */
  context: string;
}

/** The catalog may return several matches; the page's own slug wins, then a variant of it. */
function pick(products: CatalogProduct[] | undefined, slug: string): CatalogProduct | null {
  if (!Array.isArray(products) || !products.length) return null;
  return (
    products.find((product) => product.linkText === slug) ||
    products.find((product) => product.linkText && slug.startsWith(`${product.linkText}-`)) ||
    null
  );
}

async function fetchJson(path: string): Promise<any> {
  try {
    const response = await fetch(storeApi(path), { headers: { Accept: 'application/json' } });
    return response.ok ? await response.json() : null;
  } catch {
    return null;
  }
}

/** Numeric ids are compared and printed without leading zeros, like the widget. */
function cleanId(id: unknown): string | null {
  if (id === null || id === undefined || id === '') return null;
  const text = String(id);
  return /^\d+$/.test(text) ? text.replace(/^0+/, '') || '0' : text;
}

/** The SKU the visitor is looking at: `?skuId=`, then the page's structured data. */
function selectedSkuId(product: CatalogProduct): string | null {
  const fromUrl = cleanId(new URLSearchParams(window.location.search).get('skuId'));
  if (fromUrl) return fromUrl;
  for (const script of Array.from(document.querySelectorAll('script[type="application/ld+json"]'))) {
    try {
      const data = JSON.parse(script.textContent || 'null');
      for (const entry of Array.isArray(data) ? data : [data]) {
        const sku = cleanId(entry?.sku);
        if (sku) return sku;
      }
    } catch {
      // A malformed block on the page is not ours to fix.
    }
  }
  return cleanId(product.items?.[0]?.itemId);
}

function attributesOf(product: CatalogProduct): Record<string, string> {
  const attributes: Record<string, string> = {};
  for (const property of product.properties ?? []) {
    if (!property?.name || SKIPPED_PROPERTIES.has(property.name)) continue;
    attributes[property.name] = (property.values ?? []).join(', ');
  }
  return attributes;
}

function describeSku(item: CatalogItem): string {
  const offer = item.sellers?.[0]?.commertialOffer;
  const stock =
    offer?.AvailableQuantity === undefined || offer?.AvailableQuantity === null
      ? 'Could not determine stock'
      : offer.AvailableQuantity > 0
        ? 'Available'
        : 'Unavailable';
  const variations = (item.variations ?? []).map((variation) => {
    if (typeof variation === 'string') {
      const values = item[variation];
      return `${variation}: ${Array.isArray(values) ? values.join(', ') : 'N/A'}`;
    }
    return `${variation.name}: ${variation.values?.join(', ') || 'N/A'}`;
  });
  const suffix = variations.length ? ` (${variations.join(', ')})` : '';
  return `- SKU ${cleanId(item.itemId) ?? 'N/A'}: ${item.nameComplete || item.name || 'N/A'}${suffix} | Price: ${offer?.Price ?? 'N/A'} | ${stock}`;
}

/** Same lines, in the same order, as the official widget's product context. */
function buildContext(product: CatalogProduct, attributes: Record<string, string>, skuId: string | null): string {
  const lines = [
    `Product: ${product.productName || 'N/A'}`,
    `Brand: ${product.brand || 'N/A'}`,
    `Product ID: ${cleanId(product.productId) ?? 'N/A'}`,
    `SKU ID: ${skuId ?? 'N/A'}`,
  ];
  if (product.description) lines.push(`Description: ${product.description}`);
  const entries = Object.entries(attributes);
  if (entries.length) lines.push(`Attributes: ${entries.map(([name, value]) => `${name}: ${value}`).join(' | ')}`);
  const item = skuId ? product.items?.find((candidate) => cleanId(candidate.itemId) === skuId) : undefined;
  if (item) lines.push('\nSelected SKU:', describeSku(item));
  return lines.join('\n');
}

/**
 * The product on screen, or null when this is not a product page or the
 * catalog doesn't know the slug. Intelligent Search first, the legacy catalog
 * after, like the official widget.
 */
export async function resolveStartersProduct(fallbackAccount?: string): Promise<StartersProduct | null> {
  const pathname = window.location.pathname;
  if (!isProductPage(pathname)) return null;
  const slug = slugOf(pathname);
  const account = getVtexAccount() || fallbackAccount;
  if (!slug || !account) return null;

  const search = await fetchJson(`/api/io/_v/api/intelligent-search/product_search/${encodeURIComponent(slug)}`);
  let product = pick(search?.products, slug);
  if (!product) product = pick(await fetchJson(`/api/catalog_system/pub/products/search/${encodeURIComponent(slug)}/p`), slug);
  if (!product?.linkText) return null;

  const attributes = attributesOf(product);
  return {
    request: {
      account,
      linkText: product.linkText,
      productPath: pathname,
      ...(product.productName ? { productName: product.productName } : {}),
      ...(product.description ? { description: product.description } : {}),
      ...(product.brand ? { brand: product.brand } : {}),
      ...(Object.keys(attributes).length ? { attributes } : {}),
    },
    context: buildContext(product, attributes, selectedSkuId(product)),
  };
}
