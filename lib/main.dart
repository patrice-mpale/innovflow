import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'local_storage.dart';
import 'push.dart';

const String supabaseUrl = 'https://ptwbrjrautbwdbpbfupd.supabase.co';
const String supabaseAnonKey =
    'sb_publishable_--TjQOhr4xHdSlXcKrq6SA_28ruZ9OP';

final SupabaseClient supabase = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  await initPush();
  runApp(const TombdoPwaApp());
}

/// Convertit un numéro congolais en identifiant e-mail technique pour Supabase Auth.
/// Un même numéro écrit 081..., +24381... ou 24381... produit le même identifiant.
String phoneToFakeEmail(String rawPhone, {String defaultCountryCode = '243'}) {
  var digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('00')) digits = digits.substring(2);
  if (digits.startsWith('0')) {
    digits = '$defaultCountryCode${digits.substring(1)}';
  }
  if (digits.isEmpty) throw const FormatException('Numéro de téléphone invalide.');
  return '$digits@tombdo.app';
}

class TombdoPwaApp extends StatelessWidget {
  const TombdoPwaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tombdo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0879B9),
          primary: const Color(0xFF0879B9),
          secondary: const Color(0xFF20A464),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F8FC),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0879B9),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FBFE),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD7E6F0)),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

/// Réagit à la session Supabase : la session est conservée par supabase_flutter.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  /// Serveur d'abord ; copie locale si le serveur est injoignable.
  Future<Map<String, dynamic>> _loadProfile(String userId) async {
    try {
      final profile =
          await supabase.from('clients').select().eq('id', userId).single();
      await LocalStore.saveJson(LocalStore.profileKey(userId), profile);
      return profile;
    } catch (_) {
      final cached =
          await LocalStore.readMap(LocalStore.profileKey(userId));
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final user = supabase.auth.currentUser;
        if (user == null) return const LoginScreen();
        return FutureBuilder<Map<String, dynamic>>(
          key: ValueKey(user.id),
          future: _loadProfile(user.id),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (profileSnapshot.hasError || !profileSnapshot.hasData) {
              return ProfileRecoveryScreen(
                message: profileSnapshot.error?.toString() ??
                    'Le profil client est introuvable.',
              );
            }
            return HomeScreen(profile: profileSnapshot.data!);
          },
        );
      },
    );
  }
}

class ProfileRecoveryScreen extends StatelessWidget {
  final String message;
  const ProfileRecoveryScreen({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tombdo')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 54, color: Colors.orange),
              const SizedBox(height: 12),
              const Text('Profil indisponible',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () async => supabase.auth.signOut(),
                child: const Text('Se déconnecter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _phone = TextEditingController();
  final _avenue = TextEditingController();
  final _streetNumber = TextEditingController();
  final _floor = TextEditingController(text: '0');
  final _password = TextEditingController();

  bool _isRegister = true;
  bool _loading = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _restorePhone();
  }

  Future<void> _restorePhone() async {
    final phone = await LocalStore.readPhone();
    if (!mounted || phone == null || _phone.text.isNotEmpty) return;
    setState(() {
      _phone.text = phone;
      _isRegister = false;
    });
  }

  @override
  void dispose() {
    _username.dispose();
    _phone.dispose();
    _avenue.dispose();
    _streetNumber.dispose();
    _floor.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool error = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final phone = _phone.text.trim();
      final syntheticEmail = phoneToFakeEmail(phone);
      final password = _password.text;

      if (_isRegister) {
        // Le trigger SQL on_auth_user_created_client crée la ligne clients.
        // Les métadonnées doivent donc contenir tous les champs NOT NULL.
        final response = await supabase.auth.signUp(
          email: syntheticEmail,
          password: password,
          data: {
            'username': _username.text.trim(),
            'phone': phone,
            'avenue': _avenue.text.trim(),
            'street_number': _streetNumber.text.trim(),
            'floor': int.parse(_floor.text.trim()),
          },
        );

        await LocalStore.savePhone(phone);

        if (response.session == null) {
          _showMessage(
            'Compte créé. La confirmation e-mail semble activée dans Supabase. '
            'Désactive-la dans Authentication > Providers > Email, puis connecte-toi.',
          );
          setState(() => _isRegister = false);
          return;
        }
        _showMessage('Compte créé avec succès.', error: false);
      } else {
        await supabase.auth.signInWithPassword(
          email: syntheticEmail,
          password: password,
        );
        await LocalStore.savePhone(phone);
      }
      // AuthGate prend le relais grâce au flux de session Supabase.
    } on AuthException catch (e) {
      _showMessage(e.message);
    } on PostgrestException catch (e) {
      _showMessage('Erreur de base de données : ${e.message}');
    } on FormatException catch (e) {
      _showMessage(e.message);
    } catch (e) {
      _showMessage('Une erreur est survenue : $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F9FF),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.water_drop_rounded,
                          size: 56, color: Color(0xFF0284C7)),
                      const SizedBox(height: 10),
                      const Text('Tombdo',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0284C7))),
                      const SizedBox(height: 4),
                      Text(
                        _isRegister
                            ? 'Créez votre compte pour commander'
                            : 'Connectez-vous à votre compte',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 22),
                      if (_isRegister) ...[
                        TextFormField(
                          controller: _username,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Nom utilisateur',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) => _isRegister &&
                                  (v == null || v.trim().isEmpty)
                              ? 'Nom obligatoire'
                              : null,
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Numéro de téléphone',
                          hintText: '0812345678 ou +243812345678',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (v) {
                          final digits =
                              (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                          return digits.length < 8
                              ? 'Numéro de téléphone invalide'
                              : null;
                        },
                      ),
                      if (_isRegister) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _avenue,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Avenue',
                            prefixIcon: Icon(Icons.signpost_outlined),
                          ),
                          validator: (v) => _isRegister &&
                                  (v == null || v.trim().isEmpty)
                              ? 'Avenue obligatoire'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _streetNumber,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'N°',
                                  prefixIcon: Icon(Icons.tag),
                                ),
                                validator: (v) => _isRegister &&
                                        (v == null || v.trim().isEmpty)
                                    ? 'N° requis'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                controller: _floor,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Étage',
                                  helperText: '0 si rez-de-chaussée',
                                  prefixIcon: Icon(Icons.layers_outlined),
                                ),
                                validator: (v) {
                                  final n = int.tryParse((v ?? '').trim());
                                  return n == null || n < 0
                                      ? 'Étage invalide'
                                      : null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _password,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: 'Mot de passe',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off),
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: (v) => (v ?? '').length < 6
                            ? '6 caractères minimum'
                            : null,
                        onFieldSubmitted: (_) => _loading ? null : _submit(),
                      ),
                      const SizedBox(height: 22),
                      FilledButton(
                        onPressed: _loading ? null : _submit,
                        style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14)),
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : Text(_isRegister
                                ? 'Créer mon compte'
                                : 'Se connecter'),
                      ),
                      TextButton(
                        onPressed: _loading
                            ? null
                            : () => setState(() => _isRegister = !_isRegister),
                        child: Text(_isRegister
                            ? 'J’ai déjà un compte : me connecter'
                            : 'Créer un nouveau compte'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum WaterModelType {
  bidon5L('Bidon 5L'),
  paquet12('Paquet 12 bouteilles'),
  bidonFontaine('Bidon fontaine'),
  autre('Autre');

  final String label;
  const WaterModelType(this.label);
}

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> profile;
  const HomeScreen({super.key, required this.profile});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  WaterModelType? _selectedModel;
  late Map<String, dynamic> _profile;

  @override
  void initState() {
    super.initState();
    _profile = Map<String, dynamic>.from(widget.profile);
    isAdmin().then((value) {
      if (mounted) setState(() => _isAdmin = value);
    });
  }

  bool _isAdmin = false;

  Future<void> _enablePush() async {
    final message = await enablePush();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openProfile() async {
    final updated = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => ProfileDialog(profile: _profile),
    );
    if (updated == null || !mounted) return;
    try {
      // Le numéro sert d'identifiant de connexion : il n'est pas modifiable ici.
      await supabase.from('clients').update({
        'username': updated['username'],
        'avenue': updated['avenue'],
        'street_number': updated['street_number'],
        'floor': updated['floor'],
      }).eq('id', supabase.auth.currentUser!.id);
      await LocalStore.saveJson(
        LocalStore.profileKey(supabase.auth.currentUser!.id),
        {..._profile, ...updated},
      );
      if (!mounted) return;
      setState(() => _profile = {..._profile, ...updated});
      _showSnack('Profil mis à jour sur le serveur.', error: false);
    } on PostgrestException catch (e) {
      _showSnack('Impossible de mettre à jour le profil : ${e.message}');
    } catch (e) {
      _showSnack('Connexion impossible, profil non modifié.');
    }
  }

  void _showSnack(String message, {bool error = true}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
    ));
  }

  Future<void> _logout() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId != null) await LocalStore.clearUser(userId);
      await removeCurrentPushToken();
      await supabase.auth.signOut();
    } catch (e) {
      _showSnack('Erreur lors de la déconnexion : $e');
    }
  }

  Future<void> _openOrder() async {
    if (_selectedModel == null) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => OrderPopupDialog(
        initialModel: _selectedModel!,
        profile: _profile,
      ),
    );
  }

  Future<void> _contactUs() async {
    final url = Uri.https('wa.me', '/243845755780',
        {'text': 'Bonjour, je vous contacte depuis Tombdo.'});
    var opened = false;
    try {
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('WhatsApp : +243 845 755 780')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = [
      (type: WaterModelType.bidon5L, title: 'Bidon 5L',
        icon: Icons.local_drink_outlined),
      (type: WaterModelType.paquet12, title: 'Paquet 12 bouteilles',
        icon: Icons.inventory_2_outlined),
      (type: WaterModelType.bidonFontaine, title: 'Bidon fontaine',
        icon: Icons.water_damage_outlined),
      (type: WaterModelType.autre, title: 'Autre',
        icon: Icons.add_circle_outline),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: Row(
          children: [
            IconButton(
              tooltip: 'Historique des commandes',
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const OrderHistoryScreen())),
              icon: const Icon(Icons.history_rounded),
            ),
            IconButton(
              tooltip: 'Mon profil',
              onPressed: _openProfile,
              icon: const Icon(Icons.account_circle_outlined),
            ),
            const SizedBox(width: 8),
            const Text('Tombdo',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          if (_isAdmin)
            IconButton(
              tooltip: 'Activer les notifications',
              icon: const Icon(Icons.notifications_active_outlined),
              onPressed: _enablePush,
            ),
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cards.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.05,
                    ),
                    itemBuilder: (context, index) {
                      final item = cards[index];
                      final selected = _selectedModel == item.type;
                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () =>
                            setState(() => _selectedModel = item.type),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFD9F0FF)
                                : const Color(0xFFEAF5FC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFF0879B9)
                                  : const Color(0xFFC8E0EF),
                              width: selected ? 2.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(.04),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(item.icon, size: 42,
                                  color: const Color(0xFF0879B9)),
                              const SizedBox(height: 10),
                              Text(item.title,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                    color: const Color(0xFF17445F),
                                  )),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _contactUs,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF128C4A),
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 16),
                            ),
                            icon: const Icon(Icons.chat_rounded),
                            label: const Text('Nous contacter',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _selectedModel == null ? null : _openOrder,
                    style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart_rounded,
                            color: Color(0xFF39D98A), size: 22),
                        SizedBox(width: 10),
                        Text('Commander',
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});
  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late Future<List<Map<String, dynamic>>> _orders;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _orders = _fetchOrders();
  }

  Future<List<Map<String, dynamic>>> _fetchOrders() async {
    final userId = supabase.auth.currentUser!.id;
    final key = LocalStore.ordersKey(userId);
    try {
      final rows = await supabase
          .from('commandes')
          .select()
          .eq('client_id', userId)
          .order('created_at', ascending: false);
      await LocalStore.saveJson(key, rows);
      return rows;
    } catch (_) {
      final cached = await LocalStore.readList(key);
      if (cached != null) return cached;
      rethrow;
    }
  }

  String _date(dynamic value) {
    if (value == null) return '';
    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return value.toString();
    final local = parsed.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des commandes'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () => setState(_load),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _orders,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Erreur de chargement : ${snapshot.error}',
                    textAlign: TextAlign.center),
              ),
            );
          }
          final orders = snapshot.data ?? [];
          if (orders.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Aucune commande pour le moment.',
                    textAlign: TextAlign.center),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final order = orders[index];
              final isProposal = order['type_commande'] == 'proposal';
              final model = isProposal
                  ? (order['proposed_model'] ?? 'Proposition')
                  : order['model'];
              final brand = isProposal
                  ? order['proposed_brand']
                  : order['brand'];
              final amount = order['total_price'];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(isProposal
                        ? Icons.lightbulb_outline
                        : Icons.receipt_long),
                  ),
                  title: Text('$model${brand == null ? '' : ' • $brand'}'),
                  subtitle: Text(
                    '${isProposal ? 'Proposition' : 'Quantité : ${order['quantity']}'}'
                    '\nStatut : ${order['status']}'
                    '\n${_date(order['created_at'])}',
                  ),
                  isThreeLine: true,
                  trailing: amount == null
                      ? null
                      : Text('$amount FC',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0879B9))),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ProfileDialog extends StatefulWidget {
  final Map<String, dynamic> profile;
  const ProfileDialog({super.key, required this.profile});

  @override
  State<ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<ProfileDialog> {
  late final TextEditingController _username;
  late final TextEditingController _phone;
  late final TextEditingController _avenue;
  late final TextEditingController _number;
  late final TextEditingController _floor;

  @override
  void initState() {
    super.initState();
    _username = TextEditingController(
        text: widget.profile['username']?.toString() ?? '');
    _phone = TextEditingController(
        text: widget.profile['phone']?.toString() ?? '');
    _avenue = TextEditingController(
        text: widget.profile['avenue']?.toString() ?? '');
    _number = TextEditingController(
        text: widget.profile['street_number']?.toString() ?? '');
    _floor = TextEditingController(
        text: widget.profile['floor']?.toString() ?? '0');
  }

  @override
  void dispose() {
    _username.dispose();
    _phone.dispose();
    _avenue.dispose();
    _number.dispose();
    _floor.dispose();
    super.dispose();
  }

  void _save() {
    final floor = int.tryParse(_floor.text.trim());
    if (_username.text.trim().isEmpty ||
        _avenue.text.trim().isEmpty ||
        _number.text.trim().isEmpty ||
        floor == null ||
        floor < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vérifie les informations saisies.')),
      );
      return;
    }
    Navigator.pop(context, {
      'username': _username.text.trim(),
      'phone': _phone.text.trim(),
      'avenue': _avenue.text.trim(),
      'street_number': _number.text.trim(),
      'floor': floor,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(children: [
        Icon(Icons.person_outline, color: Color(0xFF0879B9)),
        SizedBox(width: 10),
        Text('Mon profil'),
      ]),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _username,
                decoration: const InputDecoration(labelText: 'Nom utilisateur'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _phone,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Téléphone',
                  helperText:
                      'Le numéro est lié à la connexion et ne peut pas être modifié ici.',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _avenue,
                decoration: const InputDecoration(labelText: 'Avenue'),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _number,
                    decoration: const InputDecoration(labelText: 'N°'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _floor,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Étage'),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler')),
        FilledButton(onPressed: _save, child: const Text('Enregistrer')),
      ],
    );
  }
}

class CatalogItem {
  final String model;
  final String brand;
  final int unitPrice;
  const CatalogItem({
    required this.model,
    required this.brand,
    required this.unitPrice,
  });

  factory CatalogItem.fromMap(Map<String, dynamic> map) {
    return CatalogItem(
      model: map['model'].toString(),
      brand: map['brand'].toString(),
      unitPrice: (map['unit_price'] as num).toInt(),
    );
  }
}

class OrderPopupDialog extends StatefulWidget {
  final WaterModelType initialModel;
  final Map<String, dynamic> profile;

  const OrderPopupDialog({
    super.key,
    required this.initialModel,
    required this.profile,
  });

  @override
  State<OrderPopupDialog> createState() => _OrderPopupDialogState();
}

class _OrderPopupDialogState extends State<OrderPopupDialog> {
  late WaterModelType _selectedModel;
  List<CatalogItem> _catalog = [];
  CatalogItem? _selectedProduct;
  bool _loadingCatalog = true;
  bool _saving = false;

  final _customModel = TextEditingController();
  final _customBrand = TextEditingController();
  final _customPrice = TextEditingController();
  final _quantityController = TextEditingController(text: '1');

  int _quantity = 1;
  bool get _isOther => _selectedModel == WaterModelType.autre;
  int get _total => (_selectedProduct?.unitPrice ?? 0) * _quantity;
  List<CatalogItem> get _productsForModel => _catalog
      .where((item) => item.model == _selectedModel.label)
      .toList();

  @override
  void initState() {
    super.initState();
    _selectedModel = widget.initialModel;
    _quantityController.addListener(_onQuantityChanged);
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    try {
      List<Map<String, dynamic>> rows;
      try {
        rows = await supabase
            .from('catalogue')
            .select('model, brand, unit_price')
            .eq('active', true)
            .order('model')
            .order('brand');
        await LocalStore.saveJson(LocalStore.catalogKey, rows);
      } catch (_) {
        final cached = await LocalStore.readList(LocalStore.catalogKey);
        if (cached == null) rethrow;
        rows = cached;
      }
      final items = rows
          .map(CatalogItem.fromMap)
          .toList();
      if (!mounted) return;
      setState(() {
        _catalog = items;
        _loadingCatalog = false;
        _selectFirstProduct();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingCatalog = false);
      _showError('Impossible de charger le catalogue : $e');
    }
  }

  void _selectFirstProduct() {
    final items = _productsForModel;
    _selectedProduct = items.isEmpty ? null : items.first;
  }

  void _onQuantityChanged() {
    final parsed = int.tryParse(_quantityController.text);
    if (mounted) {
      setState(() => _quantity = parsed != null && parsed > 0 ? parsed : 0);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
    );
  }

  bool get _canSubmit {
    if (_saving || _quantity <= 0) return false;
    if (_isOther) {
      final price = int.tryParse(_customPrice.text.trim());
      return _customModel.text.trim().isNotEmpty &&
          _customBrand.text.trim().isNotEmpty &&
          price != null &&
          price > 0;
    }
    return _selectedProduct != null;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() => _saving = true);
    try {
      final address = {
        'avenue': widget.profile['avenue'],
        'street_number': widget.profile['street_number'],
        'floor': widget.profile['floor'],
      };

      if (_isOther) {
        // Le trigger SQL prepare_commande valide les champs de proposition,
        // puis force model='Autre', brand/unit_price/total_price à NULL.
        await supabase.from('commandes').insert({
          'type_commande': 'proposal',
          'model': 'Autre',
          'quantity': _quantity,
          'proposed_model': _customModel.text.trim(),
          'proposed_brand': _customBrand.text.trim(),
          'proposed_unit_price': int.parse(_customPrice.text.trim()),
          ...address,
        });
      } else {
        final product = _selectedProduct!;
        // Le serveur relit le tarif actif et recalcule total_price.
        // Aucun prix client n'est envoyé.
        await supabase.from('commandes').insert({
          'type_commande': 'purchase',
          'model': product.model,
          'brand': product.brand,
          'quantity': _quantity,
          ...address,
        });
      }

      if (!mounted) return;
      final proposal = _isOther;
      Navigator.pop(context);
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(proposal ? 'Proposition envoyée' : 'Commande confirmée'),
          content: Text(proposal
              ? 'Votre proposition a été enregistrée et sera examinée.'
              : 'Votre commande est enregistrée et sera traitée.'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } on PostgrestException catch (e) {
      _showError('Supabase a refusé la commande : ${e.message}');
    } catch (e) {
      _showError('Erreur lors de l’enregistrement : $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _customModel.dispose();
    _customBrand.dispose();
    _customPrice.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final availableProducts = _productsForModel;
    return AlertDialog(
      title: Text(_isOther ? 'Proposer un modèle' : 'Commander'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 380,
          child: _loadingCatalog
              ? const Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: CircularProgressIndicator()),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Modèle',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<WaterModelType>(
                      value: _selectedModel,
                      decoration: const InputDecoration(isDense: true),
                      items: WaterModelType.values
                          .map((m) => DropdownMenuItem(
                              value: m, child: Text(m.label)))
                          .toList(),
                      onChanged: _saving
                          ? null
                          : (value) {
                              if (value == null) return;
                              setState(() {
                                _selectedModel = value;
                                _selectFirstProduct();
                              });
                            },
                    ),
                    if (_isOther) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _customModel,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                            labelText: 'Nom du modèle proposé'),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (_isOther)
                      TextField(
                        controller: _customBrand,
                        onChanged: (_) => setState(() {}),
                        decoration:
                            const InputDecoration(labelText: 'Marque'),
                      )
                    else if (availableProducts.isEmpty)
                      const Text(
                        'Aucun produit actif pour ce modèle dans le catalogue.',
                        style: TextStyle(color: Colors.red),
                      )
                    else
                      DropdownButtonFormField<CatalogItem>(
                        value: _selectedProduct,
                        decoration: const InputDecoration(
                            labelText: 'Marque', isDense: true),
                        items: availableProducts
                            .map((p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p.brand),
                                ))
                            .toList(),
                        onChanged: _saving
                            ? null
                            : (value) =>
                                setState(() => _selectedProduct = value),
                      ),
                    const SizedBox(height: 12),
                    if (_isOther)
                      TextField(
                        controller: _customPrice,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                            labelText: 'Prix unitaire proposé (FC)'),
                      )
                    else
                      InputDecorator(
                        decoration: const InputDecoration(
                            labelText: 'Prix unitaire (FC)', isDense: true),
                        child: Text(
                            _selectedProduct?.unitPrice.toString() ?? '—'),
                      ),
                    const SizedBox(height: 12),
                    const Text('Quantité',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    Row(
                      children: [
                        IconButton.outlined(
                          onPressed: _saving
                              ? null
                              : () {
                                  final next =
                                      (_quantity - 1).clamp(1, 999999);
                                  _quantityController.text = '$next';
                                },
                          icon: const Icon(Icons.remove),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration:
                                const InputDecoration(isDense: true),
                          ),
                        ),
                        IconButton.outlined(
                          onPressed: _saving
                              ? null
                              : () => _quantityController.text =
                                  '${_quantity + 1}',
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (!_isOther)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Prix total',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('$_total FC',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                  color: Color(0xFF0284C7),
                                )),
                          ],
                        ),
                      )
                    else
                      const Text(
                        'Le montant proposé sera soumis à validation.',
                        style: TextStyle(color: Colors.black54),
                      ),
                  ],
                ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _canSubmit ? _submit : null,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Valider'),
        ),
      ],
    );
  }
}
