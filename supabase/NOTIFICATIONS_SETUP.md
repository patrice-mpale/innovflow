# Mise en service des notifications Tombdo (Android + PWA)

Cette version conserve les écrans et le flux de commande de l'application. Elle ajoute FCM sur Android et sur le Web, l'enregistrement des jetons, l'affichage en premier plan et le déclenchement serveur après insertion d'une ligne dans `public.commandes`.

## 1. Vérifier le compte administrateur

Le SQL suppose que le propriétaire utilise le numéro `0845755780`, converti par `phoneToFakeEmail()` en `243845755780@tombdo.app`.

Dans Supabase > Authentication > Users, vérifie que ce compte existe et que son e-mail technique est exactement `243845755780@tombdo.app`. Si le compte propriétaire est différent, adapte la condition `lower(email)` dans `push.sql` avant d'exécuter le script.

## 2. Préparer les secrets Vault

Dans Supabase > SQL Editor, exécute les commandes suivantes en remplaçant les deux valeurs entre chevrons. Utilise une valeur secrète aléatoire longue pour le secret webhook (au moins 32 caractères). La même valeur sera ajoutée aux secrets de l'Edge Function à l'étape 4.

```sql
select vault.create_secret('https://ptwbrjrautbwdbpbfupd.supabase.co', 'TOMBDO_SUPABASE_URL');
select vault.create_secret('<SECRET_WEBHOOK_LONG_ALEATOIRE>', 'TOMBDO_WEBHOOK_SECRET');
```

L'extension `pg_net` et Supabase Vault doivent être disponibles dans le projet. `push.sql` active `pg_net` si l'extension est installable dans ce projet. Si `vault.create_secret` ou `net.http_post` est introuvable, active Vault et pg_net dans Database > Extensions, puis relance les commandes correspondantes.

## 3. Exécuter le SQL

Exécute tout le contenu de `supabase/push.sql` dans Supabase SQL Editor. Le trigger `trg_notify_admin_new_order` écoute les nouvelles insertions dans `public.commandes` et appelle l'Edge Function. Les commandes d'achat et les propositions « Autre » sont donc toutes deux notifiées.

Le script suppose que `public.commandes` existe déjà, comme dans le projet Tombdo. Il n'altère pas sa structure métier.

## 4. Déployer l'Edge Function

Depuis la racine Flutter, avec Supabase CLI connecté au bon projet :

```bash
supabase functions deploy notify-order --no-verify-jwt
```

Le déploiement sans vérification JWT est nécessaire parce que le trigger PostgreSQL appelle la fonction avec le secret partagé `x-webhook-secret`. La fonction vérifie ce secret avant de traiter le contenu.

Configure les secrets de la fonction (le fichier de compte de service Firebase JSON complet doit être fourni comme valeur d'environnement, jamais dans Flutter) :

```bash
supabase secrets set WEBHOOK_SECRET='<SECRET_WEBHOOK_LONG_ALEATOIRE>'
supabase secrets set APP_URL='https://<DOMAINE_PUBLIC_DE_TA_PWA>/'
supabase secrets set FIREBASE_SERVICE_ACCOUNT='{"type":"service_account", ... }'
```

`SUPABASE_URL` et `SUPABASE_SERVICE_ROLE_KEY` sont normalement fournis automatiquement aux Edge Functions Supabase. Si ton environnement ne les fournit pas, configure-les dans les secrets du projet, sans jamais les mettre dans le code Flutter.

Dans Firebase Console > Project settings > Service accounts, génère une clé privée JSON pour le compte de service du projet Firebase `tombdo`. Vérifie que `project_id` vaut `tombdo`. Ne partage pas ce fichier dans un dépôt public ni dans l'archive Flutter.

## 5. Android

- Le package Android du fichier `google-services.json` est `com.yunidit.tombdo`; le `applicationId` Gradle doit rester identique.
- La permission Android 13+ `POST_NOTIFICATIONS` et le canal `tombdo_orders` sont ajoutés au manifeste.
- À la première connexion du compte administrateur, appuie sur l'icône cloche dans la barre Tombdo et accepte l'autorisation système.
- Réinstalle ou mets à jour l'application après compilation. Sur Android 13+, vérifie aussi Paramètres > Applications > Tombdo > Notifications.

## 6. PWA

- Déploie le dossier `web` sur un domaine HTTPS (les notifications Web Push exigent un contexte sécurisé, à l'exception de localhost).
- Le fichier `web/firebase-messaging-sw.js` doit être publié à la racine du domaine, exactement à cette adresse : `https://<domaine>/firebase-messaging-sw.js`.
- Dans Firebase Console > Project settings > Cloud Messaging, vérifie que la clé Web Push VAPID correspond à celle déclarée dans `lib/push.dart`.
- Ouvre la PWA avec le compte administrateur, appuie sur la cloche et autorise les notifications du navigateur.
- Sur Android, les navigateurs peuvent appliquer leurs propres restrictions d'économie d'énergie et de notifications de site.

## 7. Compilation Flutter

Le dossier reçu `mon_libb.zip` ne contenait pas `pubspec.yaml`; le fichier joint à cette version est repris de l'archive Claude et inclut les dépendances FCM et `flutter_local_notifications` nécessaires. Vérifie que ta version locale de Flutter/Dart satisfait le SDK déclaré dans ce pubspec avant de lancer :

```bash
flutter pub get
flutter analyze
flutter build apk --release
flutter build web --release
```

La configuration Gradle racine invalide contenant `...` a été remplacée et le plugin Google Services est déclaré dans `settings.gradle.kts`.

## 8. Test fonctionnel obligatoire

1. Connecte le compte administrateur sur Android et active la cloche.
2. Recommence sur la PWA (les deux jetons sont enregistrés séparément dans `push_tokens`).
3. Depuis un autre compte client, passe une commande d'achat normale.
4. Vérifie la notification sur Android et sur le navigateur/PWA.
5. Recommence avec une proposition « Autre ».
6. Teste chaque plateforme avec l'application ouverte, en arrière-plan puis fermée.

Si le test échoue, vérifie `push_tokens`, `admins`, les logs de l'Edge Function `notify-order`, l'historique des requêtes pg_net et les autorisations de notification du système/navigateur.

## Limites à connaître

- Les notifications dépendent d'une connexion Internet et des services Firebase/Google.
- Un navigateur ou Android peut suspendre ou bloquer les notifications si l'utilisateur les refuse, désactive les notifications du site/de l'application ou impose des restrictions batterie.
- L'archive ne contient pas les identifiants du projet Supabase/Firebase distant ni le compte de service Firebase. Le SQL, le déploiement de fonction, les secrets, les autorisations et les essais réels doivent donc être effectués dans tes consoles.
