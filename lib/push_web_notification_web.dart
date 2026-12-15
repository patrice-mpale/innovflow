import 'dart:html' as html;

void showWebNotification(String title, String body) {
  try {
    if (html.Notification.permission == 'granted') {
      html.Notification(title, body: body, icon: 'icons/Icon-192.png');
    }
  } catch (_) {
    // Certains navigateurs bloquent les notifications selon le contexte.
  }
}
