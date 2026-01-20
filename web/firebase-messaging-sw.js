// web/firebase-messaging-sw.js

// Import des scripts Firebase (compat v9)
importScripts('https://www.gstatic.com/firebasejs/9.22.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.22.2/firebase-messaging-compat.js');

// Configuration Firebase
firebase.initializeApp({
  apiKey: "AIzaSyDdhDFrYfXQQxOvIO8fvu2iZrwcxkQjofY",
  authDomain: "santeafrique-74afa.firebaseapp.com",
  projectId: "santeafrique-74afa",
  storageBucket: "santeafrique-74afa.appspot.com",
  messagingSenderId: "493397070258",
  appId: "1:493397070258:web:1dfe382d761896395794ab",
  measurementId: "G-XSH8D21F29"
});

// Récupération de l'instance Messaging
const messaging = firebase.messaging();

// Notifications reçues en arrière-plan
messaging.onBackgroundMessage(function(payload) {
  console.log('[firebase-messaging-sw.js] Notification reçue en arrière-plan:', payload);

  const notificationTitle = payload.notification?.title || 'Nouvelle notification';
  const notificationOptions = {
    body: payload.notification?.body || '',
    icon: '/icons/Icon-192.png',  // chemin vers ton icône
    data: payload.data || {},      // données supplémentaires éventuelles
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});

// Gestion du clic sur la notification
self.addEventListener('notificationclick', function(event) {
  console.log('[firebase-messaging-sw.js] Notification click reçue:', event);
  event.notification.close();

  event.waitUntil(
    clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function(clientList) {
      // Ouvre une fenêtre ou focus une fenêtre existante
      const url = event.notification.data?.url || '/';
      for (const client of clientList) {
        if (client.url === url && 'focus' in client) {
          return client.focus();
        }
      }
      if (clients.openWindow) {
        return clients.openWindow(url);
      }
    })
  );
});
