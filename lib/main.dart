import 'package:flutter/material.dart';

void main() {
  runApp(const TombdoPwaApp());
}

// ============================================================================
// UTILITAIRE SUPABASE : TRANSFORMATION NUMÉRO -> FAUX E-MAIL
// ============================================================================
/// Nettoie un numéro de téléphone et génère un e-mail synthétique déterministe
/// pour l'authentification Supabase (ex: +243 812 345 678 -> 243812345678@tombdo.app).
String phoneToFakeEmail(String rawPhone, {String defaultCountryCode = '243'}) {
  String digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) {
    return 'client@tombdo.app';
  }

  // Si l'utilisateur saisit un numéro local commençant par 0 (ex: 0812345678),
  // on remplace le 0 initial par l'indicatif pays (ex: 243).
  if (digits.startsWith('0')) {
    digits = '$defaultCountryCode${digits.substring(1)}';
  }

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
          centerTitle: false,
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
      home: const LoginScreen(),
    );
  }
}

// ============================================================================
// 1. ÉCRAN DE CONNEXION / INSCRIPTION (LOGIN - TOMBDO)
// ============================================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _avenueController = TextEditingController();
  final _numberController = TextEditingController();
  final _floorController = TextEditingController(text: '0');
  final _formKey = GlobalKey<FormState>();

  void _submitLogin() {
    if (!_formKey.currentState!.validate()) return;

    final String username = _usernameController.text.trim();
    final String phone = _phoneController.text.trim();
    final String avenue = _avenueController.text.trim();
    final String streetNumber = _numberController.text.trim();
    final int floor = int.tryParse(_floorController.text.trim()) ?? 0;
    final String fakeEmail = phoneToFakeEmail(phone);

    // TODO: Connecter ici à Supabase Auth + insertion/mise à jour du profil client :
    // - email synthétique : fakeEmail
    // - metadata / profil : username, phone, avenue, streetNumber, floor

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          username: username,
          phone: phone,
          fakeEmail: fakeEmail,
          avenue: avenue,
          streetNumber: streetNumber,
          floor: floor,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    _avenueController.dispose();
    _numberController.dispose();
    _floorController.dispose();
    super.dispose();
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
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.water_drop_rounded,
                        size: 56,
                        color: Color(0xFF0284C7),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Tombdo',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0284C7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Renseignez vos coordonnées pour commander',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 22),

                      // Nom utilisateur
                      TextFormField(
                        controller: _usernameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nom utilisateur',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez entrer votre nom utilisateur';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Numéro de téléphone
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Numéro de téléphone',
                          hintText: 'Ex: 0812345678',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (value) {
                          final digits =
                              (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                          if (digits.length < 8) {
                            return 'Veuillez entrer un numéro de téléphone valide';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Avenue
                      TextFormField(
                        controller: _avenueController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Avenue',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.signpost_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez entrer l\'avenue';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // N° et Étage côte à côte
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _numberController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'N°',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.tag),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'N° requis';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: _floorController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                labelText: 'Étage de l\'appartement',
                                helperText: '0 si vous êtes au rez-de-chaussée',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.layers_outlined),
                              ),
                              validator: (value) {
                                final parsed = int.tryParse((value ?? '').trim());
                                if (parsed == null || parsed < 0) {
                                  return 'Entrez 0 ou un étage valide';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),
                      FilledButton(
                        onPressed: _submitLogin,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Continuer',
                          style: TextStyle(fontSize: 16),
                        ),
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

// ============================================================================
// DONNÉES DE CATALOGUE
// ============================================================================
enum WaterModelType {
  bidon5L('Bidon 5L'),
  paquet12('Paquet 12 bouteilles'),
  bidonFontaine('Bidon fontaine'),
  autre('Autre');

  final String label;
  const WaterModelType(this.label);
}

const Map<WaterModelType, Map<String, int>> kCatalogPrices = {
  WaterModelType.bidon5L: {
    'Tout': 1500, // Prix unitaire exemple à ajuster selon votre tarife
  },
  WaterModelType.paquet12: {
    'Swissta': 7000,
    'Eden': 5500,
    'We': 5500,
  },
  WaterModelType.bidonFontaine: {
    'Swissta': 8000, // Prix unitaire exemple à ajuster selon votre tarif
    'Eden': 7500,
  },
};

// ============================================================================
// 2. ÉCRAN PRINCIPAL
// ============================================================================
class HomeScreen extends StatefulWidget {
  final String username;
  final String phone;
  final String fakeEmail;
  final String avenue;
  final String streetNumber;
  final int floor;

  const HomeScreen({
    super.key,
    required this.username,
    required this.phone,
    required this.fakeEmail,
    required this.avenue,
    required this.streetNumber,
    required this.floor,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  WaterModelType? _selectedModel;
  late String _username;
  late String _phone;
  late String _avenue;
  late String _streetNumber;
  late int _floor;

  @override
  void initState() {
    super.initState();
    _username = widget.username;
    _phone = widget.phone;
    _avenue = widget.avenue;
    _streetNumber = widget.streetNumber;
    _floor = widget.floor;
  }

  Future<void> _openProfile() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => ProfileDialog(
        username: _username,
        phone: _phone,
        avenue: _avenue,
        streetNumber: _streetNumber,
        floor: _floor,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _username = result['username'] as String;
      _phone = result['phone'] as String;
      _avenue = result['avenue'] as String;
      _streetNumber = result['streetNumber'] as String;
      _floor = result['floor'] as int;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil mis à jour sur cet appareil.')),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
    );
  }

  void _openOrderDialog() {
    if (_selectedModel == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => OrderPopupDialog(
        initialModel: _selectedModel!,
        username: widget.username,
        phone: widget.phone,
        fakeEmail: widget.fakeEmail,
        avenue: widget.avenue,
        streetNumber: widget.streetNumber,
        floor: widget.floor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = [
      (
        type: WaterModelType.bidon5L,
        title: 'Bidon 5L',
        icon: Icons.local_drink_outlined,
        isAdd: false,
      ),
      (
        type: WaterModelType.paquet12,
        title: 'Paquet 12 bouteilles',
        icon: Icons.inventory_2_outlined,
        isAdd: false,
      ),
      (
        type: WaterModelType.bidonFontaine,
        title: 'Bidon fontaine',
        icon: Icons.water_damage_outlined,
        isAdd: false,
      ),
      (
        type: WaterModelType.autre,
        title: 'Autre',
        icon: Icons.add_circle_outline,
        isAdd: true,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: Row(
          children: [
            IconButton(
              tooltip: 'Historique des commandes',
              onPressed: _openHistory,
              icon: const Icon(Icons.history_rounded),
            ),
            IconButton(
              tooltip: 'Mon profil',
              onPressed: _openProfile,
              icon: const Icon(Icons.account_circle_outlined),
            ),
            const SizedBox(width: 8),
            const Text('Tombdo', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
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
                  child: GridView.builder(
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
                      final isSelected = _selectedModel == item.type;

                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          setState(() {
                            _selectedModel = item.type;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFD9F0FF)
                                : const Color(0xFFEAF5FC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF0879B9)
                                  : const Color(0xFFC8E0EF),
                              width: isSelected ? 2.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                item.icon,
                                size: 42,
                                color: const Color(0xFF0879B9),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                item.title,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                  color: const Color(0xFF17445F),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _selectedModel == null ? null : _openOrderDialog,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart_rounded,
                            color: Color(0xFF39D98A), size: 22),
                        SizedBox(width: 10),
                        Text(
                          'Commander',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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

// ============================================================================
// HISTORIQUE DES COMMANDES
// Écran prêt à être relié à public.commandes via Supabase.
// ============================================================================
class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historique des commandes')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.receipt_long_rounded, size: 64, color: Color(0xFF0879B9)),
              SizedBox(height: 16),
              Text('Aucune commande affichée',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                'Votre historique apparaîtra ici dès que les commandes seront enregistrées et récupérées depuis Supabase.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// PROFIL CLIENT : consultation et modification des coordonnées
// ============================================================================
class ProfileDialog extends StatefulWidget {
  final String username;
  final String phone;
  final String avenue;
  final String streetNumber;
  final int floor;

  const ProfileDialog({
    super.key,
    required this.username,
    required this.phone,
    required this.avenue,
    required this.streetNumber,
    required this.floor,
  });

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
    _username = TextEditingController(text: widget.username);
    _phone = TextEditingController(text: widget.phone);
    _avenue = TextEditingController(text: widget.avenue);
    _number = TextEditingController(text: widget.streetNumber);
    _floor = TextEditingController(text: widget.floor.toString());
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
    final floorValue = int.tryParse(_floor.text.trim());
    if (_username.text.trim().isEmpty || _phone.text.trim().isEmpty ||
        _avenue.text.trim().isEmpty || _number.text.trim().isEmpty ||
        floorValue == null || floorValue < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez vérifier toutes les informations.')),
      );
      return;
    }
    Navigator.of(context).pop(<String, dynamic>{
      'username': _username.text.trim(),
      'phone': _phone.text.trim(),
      'avenue': _avenue.text.trim(),
      'streetNumber': _number.text.trim(),
      'floor': floorValue,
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
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: _username, decoration: const InputDecoration(labelText: 'Nom utilisateur')),
            const SizedBox(height: 10),
            TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Téléphone')),
            const SizedBox(height: 10),
            TextField(controller: _avenue, decoration: const InputDecoration(labelText: 'Avenue')),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: TextField(controller: _number, decoration: const InputDecoration(labelText: 'N°'))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: _floor, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Étage'))),
            ]),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler')),
        FilledButton(onPressed: _save, child: const Text('Enregistrer')),
      ],
    );
  }
}

// ============================================================================
// 3. POP-UP : COMMANDER / PROPOSER UN MODÈLE
// ============================================================================
class OrderPopupDialog extends StatefulWidget {
  final WaterModelType initialModel;
  final String username;
  final String phone;
  final String fakeEmail;
  final String avenue;
  final String streetNumber;
  final int floor;

  const OrderPopupDialog({
    super.key,
    required this.initialModel,
    required this.username,
    required this.phone,
    required this.fakeEmail,
    required this.avenue,
    required this.streetNumber,
    required this.floor,
  });

  @override
  State<OrderPopupDialog> createState() => _OrderPopupDialogState();
}

class _OrderPopupDialogState extends State<OrderPopupDialog> {
  late WaterModelType _selectedModel;
  String? _selectedBrand;
  int _unitPrice = 0;
  int _quantity = 1;

  // Contrôleurs utilisés lorsque le modèle est "Autre"
  final _customModelController = TextEditingController();
  final _customBrandController = TextEditingController();
  final _customUnitPriceController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');

  bool get _isOther => _selectedModel == WaterModelType.autre;

  @override
  void initState() {
    super.initState();
    _selectedModel = widget.initialModel;
    _applyPresetForModel(_selectedModel);

    _customUnitPriceController.addListener(_onCustomPriceChanged);
    _quantityController.addListener(_onQuantityChanged);
  }

  void _applyPresetForModel(WaterModelType model) {
    if (model == WaterModelType.autre) {
      _selectedBrand = null;
      _unitPrice = int.tryParse(_customUnitPriceController.text) ?? 0;
      return;
    }

    final brandsMap = kCatalogPrices[model] ?? {};
    final firstBrand = brandsMap.keys.isNotEmpty ? brandsMap.keys.first : null;
    _selectedBrand = firstBrand;
    _unitPrice = firstBrand != null ? (brandsMap[firstBrand] ?? 0) : 0;
  }

  void _onBrandChanged(String? brand) {
    if (brand == null) return;
    final brandsMap = kCatalogPrices[_selectedModel] ?? {};
    setState(() {
      _selectedBrand = brand;
      _unitPrice = brandsMap[brand] ?? 0;
    });
  }

  void _onCustomPriceChanged() {
    if (!_isOther) return;
    setState(() {
      _unitPrice = int.tryParse(_customUnitPriceController.text) ?? 0;
    });
  }

  void _onQuantityChanged() {
    final parsed = int.tryParse(_quantityController.text);
    setState(() {
      _quantity = (parsed != null && parsed > 0) ? parsed : 0;
    });
  }

  void _updateQuantityStep(int delta) {
    final next = (_quantity + delta) < 1 ? 1 : (_quantity + delta);
    _quantityController.text = next.toString();
  }

  int get _totalPrice => _unitPrice * _quantity;

  bool get _canValidate {
    if (_quantity <= 0) return false;
    if (_isOther) {
      return _customModelController.text.trim().isNotEmpty &&
          _customBrandController.text.trim().isNotEmpty &&
          _unitPrice > 0;
    }
    return _selectedBrand != null && _unitPrice > 0;
  }

  void _validate() {
    if (!_canValidate) return;

    final message = _isOther
        ? 'Votre commande sera analysée et ce modèle proposé sera ajouté sous peu. Merci pour vos retours'
        : 'Votre commande est en traitement, vous serez livré dans les 5 prochaines minutes';

    // TODO: Envoyer vers Supabase (table orders) avec :
    // - client : widget.username, widget.phone, widget.fakeEmail
    // - adresse : widget.avenue, widget.streetNumber, widget.floor
    // - produit : model, brand, unitPrice, quantity, totalPrice

    Navigator.of(context).pop();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(_isOther ? 'Proposition envoyée' : 'Commande confirmée'),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _customModelController.dispose();
    _customBrandController.dispose();
    _customUnitPriceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final availableBrands = _isOther
        ? <String>[]
        : (kCatalogPrices[_selectedModel]?.keys.toList() ?? <String>[]);

    return AlertDialog(
      title: Text(_isOther ? 'Proposer un modèle' : 'Commander'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // MODÈLE
              const Text(
                'Modèle',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<WaterModelType>(
                value: _selectedModel,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: WaterModelType.values
                    .map(
                      (m) => DropdownMenuItem(
                        value: m,
                        child: Text(m.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedModel = value;
                    _applyPresetForModel(value);
                  });
                },
              ),

              if (_isOther) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _customModelController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Nom du modèle proposé',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // MARQUE
              const Text(
                'Marque',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              if (_isOther)
                TextFormField(
                  controller: _customBrandController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Marque',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  value: _selectedBrand,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: availableBrands
                      .map(
                        (brand) => DropdownMenuItem(
                          value: brand,
                          child: Text(brand),
                        ),
                      )
                      .toList(),
                  // Pour "Bidon 5L", une seule option ("Tout") est disponible
                  onChanged:
                      _selectedModel == WaterModelType.bidon5L ? null : _onBrandChanged,
                ),

              const SizedBox(height: 12),

              // PRIX UNITAIRE (non modifiable sauf pour "Autre")
              const Text(
                'Prix unitaire',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              if (_isOther)
                TextFormField(
                  controller: _customUnitPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'Ex: 6000',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                )
              else
                TextFormField(
                  key: ValueKey('unit_price_${_selectedModel.name}_$_selectedBrand'),
                  initialValue: _unitPrice.toString(),
                  readOnly: true,
                  enabled: false,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    filled: true,
                    isDense: true,
                  ),
                ),

              const SizedBox(height: 12),

              // QUANTITÉ
              const Text(
                'Quantité',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  IconButton.outlined(
                    onPressed: () => _updateQuantityStep(-1),
                    icon: const Icon(Icons.remove),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    onPressed: () => _updateQuantityStep(1),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // PRIX TOTAL (calcul automatique, non modifiable)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Prix total',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '$_totalPrice',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: Color(0xFF0284C7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _canValidate ? _validate : null,
          child: const Text('Valider'),
        ),
      ],
    );
  }
}
