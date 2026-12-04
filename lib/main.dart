import 'package:flutter/material.dart';

void main() {
  runApp(const StartupPulseApp());
}

/// Palette bleue inspirée de l'interface générée
class BlueTheme {
  static const Color bgDark = Color(0xFF071324);
  static const Color surfaceDark = Color(0xFF0D213B);
  static const Color surfaceLight = Color(0xFF132E52);
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color accentCyan = Color(0xFF38BDF8);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
}

class StartupPulseApp extends StatelessWidget {
  const StartupPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Startup Pulse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: BlueTheme.bgDark,
        primaryColor: BlueTheme.primaryBlue,
        colorScheme: const ColorScheme.dark(
          primary: BlueTheme.primaryBlue,
          secondary: BlueTheme.accentCyan,
          surface: BlueTheme.surfaceDark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: BlueTheme.surfaceDark,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: BlueTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        cardTheme: CardThemeData(
          color: BlueTheme.surfaceDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFF1E3A5F), width: 1),
          ),
        ),
      ),
      home: const MainMobileShell(),
    );
  }
}

/// Coquille mobile principale gérant les 8 écrans
class MainMobileShell extends StatefulWidget {
  const MainMobileShell({super.key});

  @override
  State<MainMobileShell> createState() => _MainMobileShellState();
}

class _MainMobileShellState extends State<MainMobileShell> {
  // 0..3 : Onglets principaux en bas | 4..7 : Écrans accessibles via le tiroir/raccourcis
  int _currentIndex = 0;

  final List<String> _titles = [
    'Tour de Contrôle',
    'Stratégie & Expériences',
    'Croissance & Terrain',
    'Produit & Sprint',
    'Clients & Rétention',
    'Équipe & Blocages',
    'Finances & Viabilité',
    'Paramètres',
  ];

  Widget _buildCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return DashboardScreen(
          onNavigate: (index) => setState(() => _currentIndex = index),
        );
      case 1:
        return const StrategyScreen();
      case 2:
        return const GrowthScreen();
      case 3:
        return const ProductSprintScreen();
      case 4:
        return const ClientsRetentionScreen();
      case 5:
        return const TeamBlockersScreen();
      case 6:
        return const FinancesScreen();
      case 7:
        return const SettingsScreen();
      default:
        return DashboardScreen(
          onNavigate: (index) => setState(() => _currentIndex = index),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.warning_amber_rounded, color: BlueTheme.warning),
            tooltip: 'Blocages actifs',
            onPressed: () => setState(() => _currentIndex = 5),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: BlueTheme.surfaceDark,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [BlueTheme.primaryBlue, Color(0xFF0F294A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.track_changes, color: Colors.white, size: 32),
                  SizedBox(height: 8),
                  Text(
                    'PILOTAGE STARTUP',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    'Vision constante & exécution terrain',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            _drawerItem(Icons.dashboard, '1. Tour de Contrôle', 0),
            _drawerItem(Icons.flag, '2. Stratégie & Expériences', 1),
            _drawerItem(Icons.trending_up, '3. Croissance & Terrain', 2),
            _drawerItem(Icons.build_circle, '4. Produit & Sprint', 3),
            const Divider(color: Color(0xFF1E3A5F)),
            _drawerItem(Icons.people_alt, '5. Clients & Rétention', 4),
            _drawerItem(Icons.groups, '6. Équipe & Blocages', 5),
            _drawerItem(Icons.account_balance_wallet, '7. Finances & Viabilité', 6),
            _drawerItem(Icons.settings, '8. Paramètres', 7),
          ],
        ),
      ),
      body: Column(
        children: [
          // Bandeau constant de vision stratégique visible sur les vues clés
          if (_currentIndex < 4) const ConstantStrategyBanner(),
          Expanded(child: _buildCurrentScreen()),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex < 4 ? _currentIndex : 0,
        type: BottomNavigationBarType.fixed,
        backgroundColor: BlueTheme.surfaceDark,
        selectedItemColor: BlueTheme.accentCyan,
        unselectedItemColor: BlueTheme.textSecondary,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.flag), label: 'Stratégie'),
          BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: 'Croissance'),
          BottomNavigationBarItem(icon: Icon(Icons.code), label: 'Produit'),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, int index) {
    final selected = _currentIndex == index;
    return ListTile(
      leading: Icon(
        icon,
        color: selected ? BlueTheme.accentCyan : BlueTheme.textSecondary,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: selected ? BlueTheme.accentCyan : BlueTheme.textPrimary,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: selected,
      onTap: () {
        setState(() => _currentIndex = index);
        Navigator.pop(context);
      },
    );
  }
}

/// Bandeau persistant rappelant la vision et l'alignement stratégique
class ConstantStrategyBanner extends StatelessWidget {
  const ConstantStrategyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: BlueTheme.surfaceLight,
        border: Border(bottom: BorderSide(color: Color(0xFF1E4976))),
      ),
      child: Row(
        children: [
          const Icon(Icons.compass_calibration, color: BlueTheme.accentCyan, size: 18),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'CAP STRATÉGIQUE : Adoption active & rétention réelle sur le terrain',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: BlueTheme.success.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Aligné 88%',
              style: TextStyle(
                color: BlueTheme.success,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ÉCRAN 1 : Tour de contrôle (KPIs, alignement, raccourcis)
class DashboardScreen extends StatelessWidget {
  final void Function(int) onNavigate;
  const DashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const Text(
          'Indicateurs Clés (KPIs)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: const [
            _KpiCard(label: 'Comptes Actifs', value: '148', delta: '+18%', positive: true),
            _KpiCard(label: 'Rétention J+14', value: '74%', delta: '+5%', positive: true),
            _KpiCard(label: 'Revenus Mensuels', value: '1,25M', delta: '+22%', positive: true),
            _KpiCard(label: 'Blocages Ouverts', value: '2', delta: 'À traiter', positive: false),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'Accès Rapide aux Pôles',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _QuickNavTile(
          icon: Icons.people_alt,
          title: 'Clients & Rétention',
          subtitle: 'NPS, taux de churn, retours & support',
          onTap: () => onNavigate(4),
        ),
        _QuickNavTile(
          icon: Icons.groups,
          title: 'Équipe & Blocages',
          subtitle: 'Répartition des rôles & freins actifs',
          onTap: () => onNavigate(5),
        ),
        _QuickNavTile(
          icon: Icons.account_balance_wallet,
          title: 'Finances & Viabilité',
          subtitle: 'Trésorerie, burn rate, runway & coûts',
          onTap: () => onNavigate(6),
        ),
        _QuickNavTile(
          icon: Icons.settings,
          title: 'Paramètres & Seuils',
          subtitle: 'Alertes, accès membres & préférences',
          onTap: () => onNavigate(7),
        ),
      ],
    );
  }
}

/// ÉCRAN 2 : Stratégie, décisions & journal d'expériences
class StrategyScreen extends StatelessWidget {
  const StrategyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: const [
        _SectionHeader(title: 'Objectifs & Jalons Stratégiques'),
        _ProgressCard(title: 'Déploiement terrain & onboarding actif', progress: 0.72),
        _ProgressCard(title: 'Stabilisation produit & parcours mobile', progress: 0.85),
        SizedBox(height: 16),
        _SectionHeader(title: 'Journal des Hypothèses & Tests Terrain'),
        _InfoCard(
          title: 'Hypothèse #1 : Démonstration live + essai guidé',
          subtitle: 'Résultat : Forte conversion initiale -> Décision : VALIDER et standardiser.',
          badge: 'VALIDÉ',
          badgeColor: BlueTheme.success,
        ),
        _InfoCard(
          title: 'Hypothèse #2 : Relance passive sans suivi humain',
          subtitle: 'Résultat : Faible réactivation -> Décision : AJUSTER avec suivi direct.',
          badge: 'AJUSTER',
          badgeColor: BlueTheme.warning,
        ),
      ],
    );
  }
}

/// ÉCRAN 3 : Croissance & acquisition terrain
class GrowthScreen extends StatelessWidget {
  const GrowthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: const [
        _SectionHeader(title: 'Performance par Canal & Zone'),
        _InfoCard(
          title: 'Prospection terrain directe',
          subtitle: '64 prospects approchés • 29 essais lancés • CAC maîtrisé',
          badge: '45% conv.',
          badgeColor: BlueTheme.accentCyan,
        ),
        _InfoCard(
          title: 'Bouche-à-oreille & recommandations',
          subtitle: '21 nouveaux contacts qualifiés cette semaine',
          badge: '+21 leads',
          badgeColor: BlueTheme.success,
        ),
        SizedBox(height: 16),
        _SectionHeader(title: 'Entonnoir de Conversion'),
        _ProgressCard(title: 'Prospects -> Essai actif', progress: 0.45),
        _ProgressCard(title: 'Essai actif -> Utilisateur récurrent', progress: 0.68),
      ],
    );
  }
}

/// ÉCRAN 4 : Produit & exécution du sprint
class ProductSprintScreen extends StatelessWidget {
  const ProductSprintScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: const [
        _SectionHeader(title: 'État du Produit'),
        _ProgressCard(title: 'Roadmap version courante', progress: 0.78),
        SizedBox(height: 14),
        _SectionHeader(title: 'Tâches du Sprint en Cours'),
        _InfoCard(
          title: 'Optimiser la vitesse de chargement mobile',
          subtitle: 'Priorité haute • Lié à la rétention utilisateur',
          badge: 'EN COURS',
          badgeColor: BlueTheme.accentCyan,
        ),
        _InfoCard(
          title: 'Corriger un bug d’affichage sur petit écran',
          subtitle: 'Priorité critique • Assigné au pôle produit',
          badge: 'URGENT',
          badgeColor: BlueTheme.danger,
        ),
        _InfoCard(
          title: 'Ajouter l’export rapide des statistiques',
          subtitle: 'Livré et vérifié sur build de test',
          badge: 'TERMINÉ',
          badgeColor: BlueTheme.success,
        ),
      ],
    );
  }
}

/// ÉCRAN 5 : Clients, rétention & feedback
class ClientsRetentionScreen extends StatelessWidget {
  const ClientsRetentionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: const [
        _SectionHeader(title: 'Santé de la Base Clients'),
        _InfoCard(
          title: 'Taux de rétention mensuelle',
          subtitle: '84% des comptes actifs reviennent chaque semaine',
          badge: '84%',
          badgeColor: BlueTheme.success,
        ),
        _InfoCard(
          title: 'Taux de churn (attrition)',
          subtitle: '3 comptes inactifs à recontacter cette semaine',
          badge: '2.4%',
          badgeColor: BlueTheme.warning,
        ),
        SizedBox(height: 14),
        _SectionHeader(title: 'Feedback & Support'),
        _InfoCard(
          title: 'Demande : simplifier la saisie quotidienne',
          subtitle: 'Mentionné 5 fois lors des retours terrain',
          badge: 'FEEDBACK',
          badgeColor: BlueTheme.accentCyan,
        ),
      ],
    );
  }
}

/// ÉCRAN 6 : Équipe & résolution de blocages
class TeamBlockersScreen extends StatelessWidget {
  const TeamBlockersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: const [
        _SectionHeader(title: 'Blocages Actifs à Lever'),
        _InfoCard(
          title: 'Validation d’un point technique / intégration',
          subtitle: 'Responsable : Cofondateur Tech • Échéance : 48h',
          badge: 'BLOQUÉ',
          badgeColor: BlueTheme.danger,
        ),
        _InfoCard(
          title: 'Structuration des supports de suivi terrain',
          subtitle: 'Responsable : Opérations • Échéance : Cette semaine',
          badge: 'EN COURS',
          badgeColor: BlueTheme.warning,
        ),
        SizedBox(height: 14),
        _SectionHeader(title: 'Répartition de l’Équipe'),
        _InfoCard(
          title: 'Produit & Architecture',
          subtitle: 'Focus : stabilité mobile, performance & fonctionnalités clés',
          badge: 'ACTIF',
          badgeColor: BlueTheme.accentCyan,
        ),
        _InfoCard(
          title: 'Terrain, Croissance & Partenariats',
          subtitle: 'Focus : acquisition, accompagnement & retours utilisateurs',
          badge: 'ACTIF',
          badgeColor: BlueTheme.accentCyan,
        ),
      ],
    );
  }
}

/// ÉCRAN 7 : Finances & viabilité
class FinancesScreen extends StatelessWidget {
  const FinancesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: const [
        _SectionHeader(title: 'Flux & Viabilité'),
        _InfoCard(
          title: 'Trésorerie disponible',
          subtitle: 'Suivi consolidé des encaissements et réserves',
          badge: 'SAIN',
          badgeColor: BlueTheme.success,
        ),
        _InfoCard(
          title: 'Burn Rate & Runway',
          subtitle: 'Surveillance mensuelle des charges fixes et variables',
          badge: '7 MOIS',
          badgeColor: BlueTheme.accentCyan,
        ),
        _InfoCard(
          title: 'Unit Economics',
          subtitle: 'Comparaison coût d’acquisition vs valeur client',
          badge: 'EN SUIVI',
          badgeColor: BlueTheme.primaryBlue,
        ),
      ],
    );
  }
}

/// ÉCRAN 8 : Paramètres & gouvernance
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _alertsEnabled = true;
  bool _weeklyDigest = true;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const _SectionHeader(title: 'Alertes & Gouvernance'),
        Card(
          child: SwitchListTile(
            title: const Text('Alertes de dérive stratégique'),
            subtitle: const Text('Notifier si un blocage dure plus de 48h'),
            value: _alertsEnabled,
            activeTrackColor: BlueTheme.primaryBlue,
            onChanged: (v) => setState(() => _alertsEnabled = v),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            title: const Text('Bilan hebdomadaire d’équipe'),
            subtitle: const Text('Synthèse KPIs, hypothèses et priorités'),
            value: _weeklyDigest,
            activeTrackColor: BlueTheme.primaryBlue,
            onChanged: (v) => setState(() => _weeklyDigest = v),
          ),
        ),
        const SizedBox(height: 12),
        const _InfoCard(
          title: 'Équipe & Droits d’accès',
          subtitle: 'Gestion des membres cofondateurs et rôles d’édition',
          badge: 'ADMIN',
          badgeColor: BlueTheme.accentCyan,
        ),
      ],
    );
  }
}

/// Composants UI réutilisables
class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String delta;
  final bool positive;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.delta,
    required this.positive,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: BlueTheme.textSecondary, fontSize: 12)),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(
              delta,
              style: TextStyle(
                color: positive ? BlueTheme.success : BlueTheme.warning,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final String title;
  final double progress;

  const _ProgressCard({required this.title, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600))),
                Text('${(progress * 100).round()}%', style: const TextStyle(color: BlueTheme.accentCyan)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              borderRadius: BorderRadius.circular(8),
              backgroundColor: BlueTheme.bgDark,
              color: BlueTheme.primaryBlue,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final Color badgeColor;

  const _InfoCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle, style: const TextStyle(color: BlueTheme.textSecondary, fontSize: 12)),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            badge,
            style: TextStyle(color: badgeColor, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class _QuickNavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickNavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: BlueTheme.accentCyan),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: BlueTheme.textSecondary)),
        trailing: const Icon(Icons.chevron_right, color: BlueTheme.textSecondary),
        onTap: onTap,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: BlueTheme.textPrimary),
      ),
    );
  }
}