import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:amino/core/constants/app_colors.dart';
import 'package:amino/core/constants/app_strings.dart';
import 'package:amino/core/utils/date_utils.dart';
import 'package:amino/core/utils/extensions.dart';
import 'package:amino/domain/entities/meal_entry.dart';
import 'package:amino/domain/entities/user_preferences.dart';
import 'package:amino/data/repositories/user_preferences_repository_impl.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_bloc.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_event.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_state.dart';
import 'package:amino/presentation/bloc/hydration/hydration_bloc.dart';
import 'package:amino/presentation/bloc/hydration/hydration_event.dart';
import 'package:amino/presentation/bloc/hydration/hydration_state.dart';
import 'package:amino/presentation/bloc/dashboard/dashboard_bloc.dart';
import 'package:amino/presentation/bloc/dashboard/dashboard_event.dart';
import 'package:amino/presentation/bloc/dashboard/dashboard_state.dart';
import 'package:amino/presentation/screens/nutrition/ai_scan_screen.dart';
import 'package:amino/presentation/screens/nutrition/nlp_entry_screen.dart';
import 'package:amino/presentation/screens/hydration/hydration_screen.dart';
import 'package:amino/presentation/screens/meal_plan/meal_plan_screen.dart';
import 'package:amino/presentation/widgets/glass_card.dart';
import 'package:amino/presentation/widgets/macro_ring.dart';
import 'package:amino/presentation/widgets/meal_tile.dart';
import 'package:amino/presentation/widgets/bouncy_tap.dart';

class MainDashboardScreen extends StatefulWidget {
  const MainDashboardScreen({super.key});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  UserPreferences _prefs = const UserPreferences();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    context.read<NutritionBloc>().add(LoadDailyNutrition(now));
    context.read<HydrationBloc>().add(LoadHydration(now));
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final repo = context.read<UserPreferencesRepositoryImpl>();
    final prefs = await repo.getPreferences();
    if (mounted) setState(() => _prefs = prefs);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, dashState) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              // Page content
              IndexedStack(
                index: dashState.currentIndex,
                children: [
                  _buildDashboard(context),
                  const HydrationScreen(),
                  const MealPlanScreen(),
                ],
              ),
              // Floating bottom nav
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildBottomNav(context, dashState.currentIndex),
              ),
              // Floating FAB — centered over the nav
              Positioned(
                bottom: MediaQuery.paddingOf(context).bottom + 12 + 72 / 2 - 30,
                left: 0,
                right: 0,
                child: Center(child: _buildFab(context)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDashboard(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(context),
        SliverToBoxAdapter(child: 16.0.hGap),
        SliverToBoxAdapter(child: _buildMacroRings(context)),
        SliverToBoxAdapter(child: 20.0.hGap),
        SliverToBoxAdapter(child: _buildWaterCard(context)),
        SliverToBoxAdapter(child: 24.0.hGap),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              AppStrings.todaysMeals,
              style: context.textTheme.headlineMedium,
            ),
          ),
        ),
        SliverToBoxAdapter(child: 12.0.hGap),
        _buildMealsList(context),
        SliverToBoxAdapter(child: 100.0.hGap),
      ],
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 110,
      floating: true,
      pinned: false,
      backgroundColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        background: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: EdgeInsets.only(
                top: context.padding.top + 16,
                left: 20,
                right: 20,
                bottom: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${AppStrings.dashboardGreeting} ${AminoDateUtils.getGreetingPeriod()} ☀️',
                          style: context.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      BouncyTap(
                        onTap: () => _showSetTargets(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.glass,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.glassBorder),
                          ),
                          child: const Icon(
                            Icons.tune_rounded,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AminoDateUtils.formatDate(DateTime.now()),
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMacroRings(BuildContext context) {
    return BlocBuilder<NutritionBloc, NutritionState>(
      builder: (context, state) {
        double cal = 0, pro = 0, carb = 0, fib = 0;
        if (state is NutritionLoaded) {
          cal = state.totalCalories;
          pro = state.totalProtein;
          carb = state.totalCarbs;
          fib = state.totalFiber;
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GlassCard(
            child: Row(
              children: [
                // Hero calorie ring
                MacroRing(
                  current: cal,
                  goal: _prefs.dailyCalorieGoal,
                  color: AppColors.calories,
                  label: AppStrings.calorieUnit,
                  size: 140,
                  strokeWidth: 10,
                ).animate().fadeIn(delay: 100.milliseconds).scale(
                      begin: const Offset(0.8, 0.8),
                      delay: 100.milliseconds,
                      curve: Curves.easeOutBack,
                    ),
                const SizedBox(width: 24),
                // Macro progress bars
                Expanded(
                  child: Column(
                    children: [
                      _macroPillBar(
                        context,
                        label: AppStrings.protein,
                        current: pro,
                        goal: _prefs.proteinGoal,
                        color: AppColors.protein,
                        delay: 200,
                      ),
                      const SizedBox(height: 14),
                      _macroPillBar(
                        context,
                        label: AppStrings.carbs,
                        current: carb,
                        goal: _prefs.carbsGoal,
                        color: AppColors.carbs,
                        delay: 300,
                      ),
                      const SizedBox(height: 14),
                      _macroPillBar(
                        context,
                        label: AppStrings.fiber,
                        current: fib,
                        goal: _prefs.fiberGoal,
                        color: AppColors.fiber,
                        delay: 400,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _macroPillBar(
    BuildContext context, {
    required String label,
    required double current,
    required double goal,
    required Color color,
    required int delay,
  }) {
    final pct = goal > 0 ? (current / goal).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${current.toInt()}/${goal.toInt()}g',
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: pct),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return Container(
              height: 8,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(
          begin: 0.1,
          delay: Duration(milliseconds: delay),
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildWaterCard(BuildContext context) {
    return BlocBuilder<HydrationBloc, HydrationState>(
      builder: (context, state) {
        int currentMl = 0;
        int goalMl = 3000;
        double pct = 0;

        if (state is HydrationLoaded) {
          currentMl = state.currentMl;
          goalMl = state.goalMl;
          pct = state.percentage;
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: BouncyTap(
            onTap: () {
              context.read<DashboardBloc>().add(const ChangeDashboardTab(1));
            },
            child: GlassCard(
              child: Column(
                children: [
                  // Top row: icon + label + percentage
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.water.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.water_drop_rounded,
                          color: AppColors.water,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.hydration,
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '$currentMl / $goalMl ml',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${(pct * 100).toInt()}%',
                        style: context.textTheme.headlineSmall?.copyWith(
                          color: AppColors.water,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Progress bar
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: pct.clamp(0.0, 1.0)),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.water.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: value,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: AppColors.waterGradient,
                                borderRadius: BorderRadius.circular(5),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.water.withValues(alpha: 0.4),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  // Quick-add buttons
                  _buildQuickAddButtons(context),
                ],
              ),
            ),
          ),
        ).animate().fadeIn(delay: 500.milliseconds).slideY(
              begin: 0.1,
              delay: 500.milliseconds,
              curve: Curves.easeOutCubic,
            );
      },
    );
  }

  Widget _buildQuickAddButtons(BuildContext context) {
    return Row(
      children: [
        _waterButton(context, 250),
        const SizedBox(width: 8),
        _waterButton(context, 500),
      ],
    );
  }

  Widget _waterButton(BuildContext context, int ml) {
    return BouncyTap(
      onTap: () {
        context.read<HydrationBloc>().add(AddWater(ml));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.water.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.water.withValues(alpha: 0.25),
          ),
        ),
        child: Text(
          '+${ml}ml',
          style: const TextStyle(
            color: AppColors.water,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildMealsList(BuildContext context) {
    return BlocBuilder<NutritionBloc, NutritionState>(
      builder: (context, state) {
        if (state is NutritionLoaded && state.meals.isNotEmpty) {
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final meal = state.meals[index];
                return GestureDetector(
                  onLongPress: () => _showEditMeal(context, meal),
                  child: MealTile(
                    meal: meal,
                    onToggleConsumed: () {
                      context
                          .read<NutritionBloc>()
                          .add(ToggleMealConsumed(meal.id));
                    },
                    onDismiss: () {
                      context
                          .read<NutritionBloc>()
                          .add(DeleteMealEntry(meal.id));
                    },
                  ),
                ).animate().fadeIn(
                      delay: Duration(milliseconds: 100 * index),
                    ).slideX(
                      begin: 0.05,
                      delay: Duration(milliseconds: 100 * index),
                      curve: Curves.easeOutCubic,
                    );
              },
              childCount: state.meals.length,
            ),
          );
        }

        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            child: Column(
              children: [
                Icon(
                  Icons.restaurant_menu_rounded,
                  size: 48,
                  color: AppColors.textTertiary.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 16),
                Text(
                  AppStrings.noMealsYet,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.tapToAdd,
                  style: context.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSetTargets(BuildContext context) {
    final calCtrl = TextEditingController(text: _prefs.dailyCalorieGoal.toInt().toString());
    final proCtrl = TextEditingController(text: _prefs.proteinGoal.toInt().toString());
    final carbCtrl = TextEditingController(text: _prefs.carbsGoal.toInt().toString());
    final fibCtrl = TextEditingController(text: _prefs.fiberGoal.toInt().toString());

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.92),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(height: 20),
                    Row(children: [
                      Container(width: 4, height: 20, decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(width: 12),
                      Text('Daily Targets', style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 20),
                    _targetField(calCtrl, 'Calories (kcal)', AppColors.calories),
                    const SizedBox(height: 12),
                    _targetField(proCtrl, 'Protein (g)', AppColors.protein),
                    const SizedBox(height: 12),
                    _targetField(carbCtrl, 'Carbs (g)', AppColors.carbs),
                    const SizedBox(height: 12),
                    _targetField(fibCtrl, 'Fiber (g)', AppColors.fiber),
                    const SizedBox(height: 24),
                    BouncyTap(
                      onTap: () async {
                        final updated = _prefs.copyWith(
                          dailyCalorieGoal: double.tryParse(calCtrl.text) ?? _prefs.dailyCalorieGoal,
                          proteinGoal: double.tryParse(proCtrl.text) ?? _prefs.proteinGoal,
                          carbsGoal: double.tryParse(carbCtrl.text) ?? _prefs.carbsGoal,
                          fiberGoal: double.tryParse(fibCtrl.text) ?? _prefs.fiberGoal,
                        );
                        final repo = context.read<UserPreferencesRepositoryImpl>();
                        final nav = Navigator.of(ctx);
                        await repo.savePreferences(updated);
                        if (mounted) {
                          setState(() => _prefs = updated);
                          nav.pop();
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text('Save Targets', textAlign: TextAlign.center, style: TextStyle(color: AppColors.background, fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
                    ),
                    SizedBox(height: MediaQuery.paddingOf(ctx).bottom + 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _targetField(TextEditingController controller, String label, Color color) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: color.withValues(alpha: 0.7)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.glassBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color)),
        fillColor: AppColors.glass,
        filled: true,
      ),
    );
  }

  void _showEditMeal(BuildContext context, MealEntry meal) {
    final nameCtrl = TextEditingController(text: meal.displayName);
    final calCtrl = TextEditingController(text: meal.calories.toInt().toString());
    final proCtrl = TextEditingController(text: meal.protein.toInt().toString());
    final carbCtrl = TextEditingController(text: meal.carbs.toInt().toString());
    final fibCtrl = TextEditingController(text: meal.fiber.toInt().toString());
    final notesCtrl = TextEditingController(text: meal.notes ?? '');
    String? selectedType = meal.mealType;

    const mealTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.92),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                      border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(2))),
                          const SizedBox(height: 20),
                          Row(children: [
                            Container(width: 4, height: 20, decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(2))),
                            const SizedBox(width: 12),
                            Text('Edit Meal', style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                          ]),
                          const SizedBox(height: 20),
                          // Meal type chips
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: mealTypes.map((type) {
                              final isSelected = selectedType == type;
                              return BouncyTap(
                                onTap: () => setSheetState(() => selectedType = isSelected ? null : type),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.glass,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: isSelected ? AppColors.primary : AppColors.glassBorder),
                                  ),
                                  child: Text(type, style: TextStyle(color: isSelected ? AppColors.primary : AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          _targetField(nameCtrl, 'Meal name', AppColors.textPrimary),
                          const SizedBox(height: 12),
                          Row(children: [
                            Expanded(child: _targetField(calCtrl, 'Cal', AppColors.calories)),
                            const SizedBox(width: 8),
                            Expanded(child: _targetField(proCtrl, 'Pro', AppColors.protein)),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(child: _targetField(carbCtrl, 'Carb', AppColors.carbs)),
                            const SizedBox(width: 8),
                            Expanded(child: _targetField(fibCtrl, 'Fib', AppColors.fiber)),
                          ]),
                          const SizedBox(height: 12),
                          _targetField(notesCtrl, 'Notes (optional)', AppColors.textTertiary),
                          const SizedBox(height: 24),
                          BouncyTap(
                            onTap: () {
                              final updated = meal.copyWith(
                                foodItems: [nameCtrl.text.trim()],
                                calories: double.tryParse(calCtrl.text) ?? meal.calories,
                                protein: double.tryParse(proCtrl.text) ?? meal.protein,
                                carbs: double.tryParse(carbCtrl.text) ?? meal.carbs,
                                fiber: double.tryParse(fibCtrl.text) ?? meal.fiber,
                                mealType: selectedType,
                                notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                              );
                              context.read<NutritionBloc>().add(UpdateMealEntry(updated));
                              Navigator.pop(ctx);
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Text('Update Meal', textAlign: TextAlign.center, style: TextStyle(color: AppColors.background, fontWeight: FontWeight.w700, fontSize: 16)),
                            ),
                          ),
                          SizedBox(height: MediaQuery.paddingOf(ctx).bottom + 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFab(BuildContext context) {
    return BouncyTap(
      onTap: () => _showAddMenu(context),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF00E5CC), Color(0xFF00B4D8), Color(0xFF00E5CC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.5),
              blurRadius: 24,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
              blurRadius: 48,
              spreadRadius: 8,
            ),
          ],
        ),
        child: const Icon(
          Icons.add_rounded,
          color: AppColors.background,
          size: 30,
        ),
      ),
    );
  }

  void _showAddMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.92),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Title
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Add Entry',
                        style: context.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _menuItem(
                    context,
                    icon: Icons.camera_alt_rounded,
                    label: AppStrings.scanMeal,
                    subtitle: 'AI-powered image analysis',
                    color: AppColors.calories,
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<NutritionBloc>(),
                            child: const AiScanScreen(),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  _menuItem(
                    context,
                    icon: Icons.edit_note_rounded,
                    label: AppStrings.logMeal,
                    subtitle: 'Describe what you ate',
                    color: AppColors.protein,
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<NutritionBloc>(),
                            child: const NlpEntryScreen(),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: MediaQuery.paddingOf(ctx).bottom + 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _menuItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return BouncyTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: color.withValues(alpha: 0.2),
                ),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, int currentIndex) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding + 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                // Left nav items
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _navItem(
                        context,
                        icon: Icons.space_dashboard_rounded,
                        label: 'Home',
                        isSelected: currentIndex == 0,
                        onTap: () => context.read<DashboardBloc>().add(const ChangeDashboardTab(0)),
                      ),
                      _navItem(
                        context,
                        icon: Icons.water_drop_rounded,
                        label: 'Water',
                        isSelected: currentIndex == 1,
                        onTap: () => context.read<DashboardBloc>().add(const ChangeDashboardTab(1)),
                      ),
                    ],
                  ),
                ),
                // Center gap for FAB
                const SizedBox(width: 72),
                // Right nav items
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _navItem(
                        context,
                        icon: Icons.calendar_month_rounded,
                        label: 'Plan',
                        isSelected: currentIndex == 2,
                        onTap: () => context.read<DashboardBloc>().add(const ChangeDashboardTab(2)),
                      ),
                      _navItem(
                        context,
                        icon: Icons.person_rounded,
                        label: 'Profile',
                        isSelected: false,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 14 : 10,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              child: Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.textTertiary,
                size: isSelected ? 24 : 22,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textTertiary,
                letterSpacing: isSelected ? 0.3 : 0,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
