import 'package:flutter/material.dart';

void main() {
  runApp(const GoalTrackerApp());
}

// --- PALETTE DE COULEURS ---
class AppColors {
  static const Color background = Color(0xFF121214);
  static const Color cardBackground = Color(0xFF1E1E22);
  static const Color primaryPink = Color(0xFFD63864);
  static const Color primaryPinkDark = Color(0xFF4A1D2B);
  static const Color textPrimary = Color(0xFFF4F4F6);
  static const Color textSecondary = Color(0xFF9E9EA7);
  static const Color successGreen = Color(0xFF2E9E5B);
  static const Color errorRed = Color(0xFFD9383A);
  static const Color warningOrange = Color(0xFFD98A2B);
  static const Color blueAccent = Color(0xFF3B66D4);
  static const Color purpleAccent = Color(0xFF8A4FFF);
}

class GoalTrackerApp extends StatelessWidget {
  const GoalTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Objectifs & Process',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.primaryPink,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryPink,
          surface: AppColors.cardBackground,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

// --- MODÈLES DE DONNÉES ---
enum TaskStatus { pending, completed, failed }

class DailyTask {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBgColor;
  TaskStatus status;

  DailyTask({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBgColor,
    this.status = TaskStatus.pending,
  });
}

class MonthlyGoal {
  final String id;
  final String title;
  final String process;
  final String category;
  final IconData categoryIcon;
  final Color categoryColor;
  final double progress; // 0.0 à 1.0

  MonthlyGoal({
    required this.id,
    required this.title,
    required this.process,
    required this.category,
    required this.categoryIcon,
    required this.categoryColor,
    required this.progress,
  });
}

class HabitItem {
  final String title;
  final String frequency;
  final int streak;
  final int successRate;
  final IconData icon;
  final Color iconColor;
  final List<int> weekStatus; // 0: vide, 1: vert, 2: orange, 3: rouge

  HabitItem({
    required this.title,
    required this.frequency,
    required this.streak,
    required this.successRate,
    required this.icon,
    required this.iconColor,
    required this.weekStatus,
  });
}

// --- NAVIGATION PRINCIPALE ---
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  // Données initiales inspirées de tes captures
  final List<MonthlyGoal> _goals = [
    MonthlyGoal(
      id: '1',
      title: 'Se muscler le dos et les épaules',
      process: 'Trouver une salle, faire des exercices 2x par semaine',
      category: 'Sport & Santé',
      categoryIcon: Icons.fitness_center,
      categoryColor: AppColors.primaryPink,
      progress: 0.50,
    ),
    MonthlyGoal(
      id: '2',
      title: 'Prendre 2 kg',
      process: 'Manger au moins 3 fois par jour, ne pas sauter de repas',
      category: 'Nutrition',
      categoryIcon: Icons.restaurant,
      categoryColor: AppColors.warningOrange,
      progress: 0.30,
    ),
    MonthlyGoal(
      id: '3',
      title: 'Valider l\'appli MVP',
      process: 'Tester l\'application auprès des gérants de salon pendant 2 semaines',
      category: 'Travail',
      categoryIcon: Icons.work,
      categoryColor: AppColors.blueAccent,
      progress: 0.10,
    ),
  ];

  final List<DailyTask> _dailyTasks = [
    DailyTask(
      id: 't1',
      title: 'Muscler dos & épaules',
      subtitle: 'Tâche liée',
      icon: Icons.directions_bike,
      iconBgColor: AppColors.blueAccent,
      status: TaskStatus.pending,
    ),
    DailyTask(
      id: 't2',
      title: 'Manger 3 repas',
      subtitle: 'Habitude liée',
      icon: Icons.home,
      iconBgColor: AppColors.warningOrange,
      status: TaskStatus.completed,
    ),
    DailyTask(
      id: 't3',
      title: 'Tester l\'appli MVP',
      subtitle: 'Tâche liée',
      icon: Icons.access_time_filled,
      iconBgColor: AppColors.primaryPink,
      status: TaskStatus.failed,
    ),
    DailyTask(
      id: 't4',
      title: 'Bilan journalier',
      subtitle: 'Habitude',
      icon: Icons.wb_sunny,
      iconBgColor: AppColors.blueAccent,
      status: TaskStatus.completed,
    ),
  ];

  void _addGoal(MonthlyGoal newGoal) {
    setState(() {
      _goals.insert(0, newGoal);
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      TodayScreen(tasks: _dailyTasks),
      const HabitsScreen(),
      MonthlyGoalsScreen(goals: _goals, onAddGoal: _addGoal),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: screens[_currentIndex]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: Color(0xFF252529), width: 1)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.fact_check_outlined, 'Aujourd\'hui'),
            _buildNavItem(1, Icons.workspace_premium_outlined, 'Habitudes'),
            _buildNavItem(2, Icons.track_changes, 'Objectifs'),
            _buildNavItem(3, Icons.person_outline, 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final bool isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryPinkDark : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              color: isSelected ? AppColors.primaryPink : AppColors.textSecondary,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? AppColors.primaryPink : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ÉCRAN 1 : AUJOURD'HUI (Suivi Quotidien)
// ============================================================================
class TodayScreen extends StatefulWidget {
  final List<DailyTask> tasks;

  const TodayScreen({super.key, required this.tasks});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  int _selectedDayIndex = 3; // Sam 5 sélectionné par défaut

  final List _days = [
    {'day': 'Mer', 'num': '2'},
    {'day': 'Jeu', 'num': '3'},
    {'day': 'Ven', 'num': '4'},
    {'day': 'Sam', 'num': '5'},
    {'day': 'Dim', 'num': '6'},
    {'day': 'Lun', 'num': '7'},
  ];

  void _cycleTaskStatus(DailyTask task) {
    setState(() {
      if (task.status == TaskStatus.pending) {
        task.status = TaskStatus.completed;
      } else if (task.status == TaskStatus.completed) {
        task.status = TaskStatus.failed;
      } else {
        task.status = TaskStatus.pending;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aujourd\'hui'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.calendar_today_outlined), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Carrousel des jours
          SizedBox(
            height: 75,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _days.length,
              itemBuilder: (context, index) {
                final bool isSelected = _selectedDayIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDayIndex = index),
                  child: Container(
                    width: 56,
                    margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryPink : AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _days[index]['day']!,
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _days[index]['num']!,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(color: Color(0xFF252529), height: 20),
          // Liste des tâches / process du jour
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: widget.tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final task = widget.tasks[index];
                return InkWell(
                  onTap: () => _cycleTaskStatus(task),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: task.iconBgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(task.icon, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                task.subtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildStatusIndicator(task.status),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryPink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () {
          // Action pour ajouter une tâche rapide
        },
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildStatusIndicator(TaskStatus status) {
    switch (status) {
      case TaskStatus.completed:
        return Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: AppColors.successGreen,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: Colors.black, size: 18),
        );
      case TaskStatus.failed:
        return Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: AppColors.errorRed,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.close, color: Colors.black, size: 18),
        );
      case TaskStatus.pending:
        return Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.textSecondary, width: 1.5),
          ),
        );
    }
  }
}

// ============================================================================
// ÉCRAN 2 : OBJECTIFS DU MOIS & PROCESS
// ============================================================================
class MonthlyGoalsScreen extends StatelessWidget {
  final List<MonthlyGoal> goals;
  final Function(MonthlyGoal) onAddGoal;

  const MonthlyGoalsScreen({
    super.key,
    required this.goals,
    required this.onAddGoal,
  });

  void _showAddGoalBottomSheet(BuildContext context) {
    final titleController = TextEditingController();
    final processController = TextEditingController();
    String selectedCategory = 'Sport & Santé';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nouvel Objectif Mensuel',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Objectif (ex: Prendre 2 kg)',
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: processController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Processus à mettre en place (ex: 3 repas/jour)',
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    if (titleController.text.isNotEmpty &&
                        processController.text.isNotEmpty) {
                      onAddGoal(
                        MonthlyGoal(
                          id: DateTime.now().toString(),
                          title: titleController.text,
                          process: processController.text,
                          category: selectedCategory,
                          categoryIcon: Icons.flag,
                          categoryColor: AppColors.primaryPink,
                          progress: 0.0,
                        ),
                      );
                      Navigator.pop(ctx);
                    }
                  },
                  child: const Text(
                    'Enregistrer l\'objectif',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Objectifs du Mois'),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_month), onPressed: () {}),
          IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 8),
            // Bouton principal "+ Nouvel Objectif"
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => _showAddGoalBottomSheet(context),
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text(
                  'Nouvel Objectif',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Liste des cartes d'objectifs
            Expanded(
              child: ListView.separated(
                itemCount: goals.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final goal = goals[index];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    goal.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Processus',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    goal.process,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Jauge circulaire de progression
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 58,
                                  height: 58,
                                  child: CircularProgressIndicator(
                                    value: goal.progress,
                                    strokeWidth: 5,
                                    backgroundColor: const Color(0xFF2E2E34),
                                    valueColor: const AlwaysStoppedAnimation<Color>(
                                      AppColors.primaryPink,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${(goal.progress * 100).toInt()}%',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: goal.categoryColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                goal.categoryIcon,
                                size: 16,
                                color: goal.categoryColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              goal.category,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Spacer(),
                            _smallActionBtn(Icons.edit),
                            const SizedBox(width: 8),
                            _smallActionBtn(Icons.open_in_new),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallActionBtn(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.primaryPinkDark,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 16, color: AppColors.textPrimary),
    );
  }
}

// ============================================================================
// ÉCRAN 3 : HABITUDES (Vue hebdomadaire comme sur l'appli de ton ami)
// ============================================================================
class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<HabitItem> habits = [
      HabitItem(
        title: 'Manger 3 repas complets',
        frequency: 'Quotidiennement',
        streak: 5,
        successRate: 84,
        icon: Icons.restaurant,
        iconColor: AppColors.warningOrange,
        weekStatus: [1, 1, 3, 1, 1, 2, 1],
      ),
      HabitItem(
        title: 'Séance Dos & Épaules',
        frequency: '2x par semaine',
        streak: 3,
        successRate: 92,
        icon: Icons.fitness_center,
        iconColor: AppColors.primaryPink,
        weekStatus: [1, 0, 0, 1, 0, 0, 1],
      ),
      HabitItem(
        title: 'Bilan journalier & Code',
        frequency: 'Quotidiennement',
        streak: 12,
        successRate: 76,
        icon: Icons.code,
        iconColor: AppColors.blueAccent,
        weekStatus: [1, 1, 2, 2, 1, 1, 1],
      ),
    ];

    final List<String> weekDays = ['Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam'];
    final List<String> weekDates = ['29', '30', '1', '2', '3', '4', '5'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habitudes'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: habits.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final habit = habits[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: habit.iconColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              habit.frequency,
                              style: TextStyle(fontSize: 11, color: habit.iconColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: habit.iconColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(habit.icon, color: Colors.white, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Grille des 7 jours de la semaine
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (i) {
                    Color borderColor = const Color(0xFF35353C);
                    if (habit.weekStatus[i] == 1) borderColor = AppColors.successGreen;
                    if (habit.weekStatus[i] == 2) borderColor = AppColors.warningOrange;
                    if (habit.weekStatus[i] == 3) borderColor = AppColors.errorRed;

                    return Column(
                      children: [
                        Text(
                          weekDays[i],
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: borderColor, width: 2),
                          ),
                          child: Text(
                            weekDates[i],
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
                const Divider(color: Color(0xFF2C2C32), height: 24),
                Row(
                  children: [
                    const Icon(Icons.link, size: 16, color: AppColors.blueAccent),
                    const SizedBox(width: 4),
                    Text('${habit.streak}j', style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 14),
                    const Icon(Icons.check_circle_outline, size: 16, color: AppColors.blueAccent),
                    const SizedBox(width: 4),
                    Text('${habit.successRate}%', style: const TextStyle(fontSize: 13)),
                    const Spacer(),
                    const Icon(Icons.bar_chart, size: 18, color: AppColors.textSecondary),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// ÉCRAN 4 : PROFIL & CATÉGORIES
// ============================================================================
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List _categories = [
      {'name': 'Sport', 'count': '4 saisies', 'icon': Icons.fitness_center, 'color': AppColors.primaryPink},
      {'name': 'Nutrition', 'count': '12 saisies', 'icon': Icons.restaurant, 'color': AppColors.warningOrange},
      {'name': 'Travail', 'count': '8 saisies', 'icon': Icons.work, 'color': AppColors.blueAccent},
      {'name': 'Dev Perso', 'count': '3 saisies', 'icon': Icons.wb_sunny, 'color': AppColors.purpleAccent},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Catégories')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte de statistiques globales
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statColumn('3', 'Objectifs\nActifs'),
                  _statColumn('78%', 'Discipline\nGlobale'),
                  _statColumn('12 j', 'Série\nRecord'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Mes Catégories',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
              ),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: cat['color'],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(cat['icon'], color: Colors.white, size: 20),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cat['name'],
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Text(
                            cat['count'],
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _statColumn(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryPink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}