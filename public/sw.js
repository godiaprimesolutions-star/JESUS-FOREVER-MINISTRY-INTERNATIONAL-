
/* JFM offline-first service worker.
 * Caches the public app shell after the first successful online visit.
 * Never caches POST requests, API responses, authentication data or third-party sites.
 */
const CACHE_VERSION = 'jfm-shell-v2';

const CORE_ASSETS = [
  './',
  './index.html',
  './manifest.webmanifest',
  './offline.html',
  './icons/jfm-icon-192.png',
  './icons/jfm-icon-512.png',
  './icons/jfm-icon-192.svg',
  './icons/jfm-icon-512.svg'
];

self.addEventListener('install', event => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE_VERSION);
    await cache.addAll(CORE_ASSETS);
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();

    await Promise.all(
      keys
        .filter(key => key.startsWith('jfm-') && key !== CACHE_VERSION)
        .map(key => caches.delete(key))
    );

    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;

  if (request.method !== 'GET') return;

  const url = new URL(request.url);

  if (url.origin !== self.location.origin) return;
  if (url.pathname.startsWith('/api/')) return;

  if (request.mode === 'navigate') {
    event.respondWith((async () => {
      const cache = await caches.open(CACHE_VERSION);

      try {
        const fresh = await fetch(request);

        if (fresh && fresh.ok) {
          await cache.put('./index.html', fresh.clone());
        }

        return fresh;
      } catch (_) {
        return (
          (await cache.match('./index.html')) ||
          (await cache.match('./offline.html'))
        );
      }
    })());

    return;
  }

  event.respondWith((async () => {
    const cache = await caches.open(CACHE_VERSION);
    const cached = await cache.match(request);

    if (cached) return cached;

    try {
      const fresh = await fetch(request);

      if (
        fresh &&
        fresh.ok &&
        fresh.type === 'basic' &&
        !request.url.includes('/api/')
      ) {
        await cache.put(request, fresh.clone());
      }

      return fresh;
    } catch (_) {
      return cached || Response.error();
    }
  })());
});
