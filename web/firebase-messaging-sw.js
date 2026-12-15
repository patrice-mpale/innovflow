/* Service worker Firebase Cloud Messaging pour Tombdo PWA. */
importScripts('https://www.gstatic.com/firebasejs/12.0.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/12.0.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyCm9PaG-aHdNiatVcsd6j2m5i7M0X_rghI',
  appId: '1:257455055808:web:5efa79d48d6476312c1e25',
  messagingSenderId: '257455055808',
  projectId: 'tombdo',
  authDomain: 'tombdo.firebaseapp.com',
  storageBucket: 'tombdo.firebasestorage.app',
});

const messaging = firebase.messaging();

// Les messages contenant un bloc "notification" sont affichés automatiquement
// par le SDK Firebase lorsque la PWA est en arrière-plan ou fermée.
messaging.onBackgroundMessage((payload) => {
  if (payload.notification) return;
  const title = payload.data?.title || 'Nouvelle commande Tombdo';
  const options = {
    body: payload.data?.body || 'Une nouvelle commande vient d’être reçue.',
    icon: '/icons/Icon-192.png',
    badge: '/icons/Icon-192.png',
    data: { url: self.registration.scope },
  };
  return self.registration.showNotification(title, options);
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const target = event.notification.data?.url || self.registration.scope;
  event.waitUntil((async () => {
    const clientsList = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    for (const client of clientsList) {
      if ('focus' in client) {
        await client.focus();
        if ('navigate' in client) await client.navigate(target);
        return;
      }
    }
    if (self.clients.openWindow) await self.clients.openWindow(target);
  })());
});
