// Web Push handling, loaded into the generated service worker via workbox.importScripts.
// Browsers penalise silent pushes, so every push shows a notification.

self.addEventListener('push', (event) => {
  let data = {};
  try {
    data = event.data ? event.data.json() : {};
  } catch (_) {
    try {
      data = { body: event.data.text() };
    } catch (_) {
      data = {};
    }
  }
  const title = typeof data.title === 'string' && data.title ? data.title : 'FORGE';
  const body = typeof data.body === 'string' ? data.body : '';
  const tag = typeof data.tag === 'string' && data.tag ? data.tag : 'forge-rest';
  const url = typeof data.url === 'string' && data.url.startsWith('/') ? data.url : '/';
  event.waitUntil(
    self.registration.showNotification(title, {
      body,
      tag,
      renotify: true,
      icon: '/icon-192.png',
      badge: '/icon-192.png',
      data: { url },
    }),
  );
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const path = (event.notification.data && event.notification.data.url) || '/';
  const target = new URL(path, self.location.origin).href;
  event.waitUntil(
    (async () => {
      const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
      const own = windows.filter((c) => c.url.startsWith(self.location.origin));
      const client = own.find((c) => c.focused) || own.find((c) => c.visibilityState === 'visible') || own[0];
      if (client) {
        try {
          if (client.url !== target && 'navigate' in client) await client.navigate(target);
        } catch (_) {
          /* navigation can fail for uncontrolled clients; focusing is enough */
        }
        return client.focus();
      }
      return self.clients.openWindow(target);
    })(),
  );
});
