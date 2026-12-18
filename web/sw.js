'use strict';

// Keeps the web app's files on the device, so a repeat visit opens from
// disk without waiting on the network, and the app opens offline.
//
// tool/web_cache_bust.dart fills in the two names below after each build
// and adds the code that registers this file to index.html. Until then
// (flutter run, a local build) nothing registers it.
//
// Every deploy changes BUILD, so the browser sees a new worker. It fetches
// the new index.html, takes over, and drops the previous build's files.
// The page that is open keeps running the old build until it is reloaded
// (lib/services/update_check.dart offers that).
//
// To switch this off for everyone, publish a sw.js that only unregisters:
//   self.addEventListener('install', () => self.skipWaiting());
//   self.addEventListener('activate', () => self.registration.unregister());

const BUILD = '__BUILD_ID__';
// The engine's folder, named after the engine revision: 'canvaskit-<rev>/'.
const ENGINE_DIR = '__ENGINE_DIR__';

const SCOPE = self.registration.scope;
const SCOPE_PATH = new URL(SCOPE).pathname;
// This build's files. A new build starts a new one.
const APP_CACHE = `cashflow-app-${BUILD}`;
// The engine changes only with a Flutter upgrade, so it outlives builds.
const ENGINE_CACHE = `cashflow-engine-${ENGINE_DIR.replace(/\/$/, '')}`;

// Always from the network: the deploy check, this file, and the plain
// pages that are not part of the app.
const NETWORK_ONLY = [
  /^build_id\.txt$/,
  /^sw\.js$/,
  /^auth-callback\.html$/,
  /^(privacy|delete-account)(\/|$)/,
];

/// Where a file of the app is kept, or null if it is not kept at all.
/// `fresh` files have the build or engine in their address, so a copy the
/// browser already holds is the right one. The rest keep their address
/// from build to build and are checked with the server when first stored.
function plan(url) {
  if (url.origin !== self.location.origin) return null;
  if (!url.pathname.startsWith(SCOPE_PATH)) return null;
  const path = url.pathname.slice(SCOPE_PATH.length);
  if (NETWORK_ONLY.some((skip) => skip.test(path))) return null;
  if (/^canvaskit-[0-9a-f]+\//.test(path)) {
    // Another engine's files belong to another build.
    return path.startsWith(ENGINE_DIR) ? { cache: ENGINE_CACHE, fresh: true, path } : null;
  }
  const version = url.searchParams.get('v');
  if (version !== null && version !== BUILD) return null;
  return { cache: APP_CACHE, fresh: version === BUILD, path };
}

function storable(response) {
  return response.status === 200 && response.type === 'basic' && !response.redirected;
}

async function store(cacheName, key, response) {
  try {
    const cache = await caches.open(cacheName);
    await cache.put(key, response);
  } catch (_) {
    // Out of space or private browsing: the network still works.
  }
}

async function fromCache(cacheName, key) {
  const cache = await caches.open(cacheName);
  return cache.match(key, { ignoreVary: true });
}

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    // Straight from the server: a copy the browser kept may be the last
    // build's. If the server still has the last build, give up for now;
    // the browser tries again on the next visit.
    const response = await fetch(new Request(SCOPE, { cache: 'reload' }));
    if (!storable(response)) throw new Error(`index.html: ${response.status}`);
    const html = await response.clone().text();
    if (!html.includes(BUILD)) throw new Error('index.html is from another build');
    const cache = await caches.open(APP_CACHE);
    await cache.put(SCOPE, response);
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const names = await caches.keys();
    await Promise.all(
      names
        .filter((name) => name.startsWith('cashflow-') && name !== APP_CACHE && name !== ENGINE_CACHE)
        .map((name) => caches.delete(name)),
    );
    await self.clients.claim();
  })());
});

/// The app itself, for any of its addresses (/cashflow/insights).
async function appShell(request) {
  const kept = await fromCache(APP_CACHE, SCOPE);
  return kept ?? fetch(request);
}

async function fromCacheOrNetwork(request, where) {
  const kept = await fromCache(where.cache, request.url);
  if (kept) return kept;
  const direct = where.fresh || request.mode === 'navigate';
  const response = await fetch(direct ? request : new Request(request, { cache: 'no-cache' }));
  if (storable(response)) await store(where.cache, request.url, response.clone());
  return response;
}

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET' || request.headers.has('range')) return;
  const where = plan(new URL(request.url));
  if (!where) return;
  // A page address has no file extension; a file opened in a tab does.
  const isPage = request.mode === 'navigate' && !/\.[a-z0-9]+$/i.test(where.path);
  event.respondWith(isPage ? appShell(request) : fromCacheOrNetwork(request, where));
});

/// On the first visit the page loads before this worker exists, so it
/// sends the list of files it loaded. The browser still holds them, so
/// keeping them here costs no second download.
async function seed(urls) {
  await Promise.all(urls.map(async (address) => {
    try {
      const url = new URL(address);
      const where = plan(url);
      if (!where || await fromCache(where.cache, url.href)) return;
      const response = await fetch(new Request(url.href, { cache: where.fresh ? 'default' : 'no-cache' }));
      if (storable(response)) await store(where.cache, url.href, response);
    } catch (_) {
      // It is stored when the app next asks for it.
    }
  }));
}

self.addEventListener('message', (event) => {
  const data = event.data;
  if (!data || data.build !== BUILD || !Array.isArray(data.seed)) return;
  event.waitUntil(seed(data.seed));
});
