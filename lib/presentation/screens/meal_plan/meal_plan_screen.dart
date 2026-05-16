import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import 'package:amino/core/constants/app_colors.dart';
import 'package:amino/core/constants/app_strings.dart';
import 'package:amino/core/utils/extensions.dart';
import 'package:amino/core/utils/date_utils.dart';
import 'package:amino/domain/entities/meal_entry.dart';
import 'package:amino/presentation/bloc/meal_plan/meal_plan_bloc.dart';
import 'package:amino/presentation/bloc/meal_plan/meal_plan_event.dart';
import 'package:amino/presentation/bloc/meal_plan/meal_plan_state.dart';

import 'dart:ui';
import 'package:amino/presentation/widgets/horizontal_calendar.dart';
import 'package:amino/presentation/widgets/meal_tile.dart';
import 'package:amino/presentation/widgets/bouncy_tap.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key});

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    context.read<MealPlanBloc>().add(LoadMealPlan(_selectedDate));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MealPlanBloc, MealPlanState>(
      builder: (context, state) {
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 100,
              floating: true,
              pinned: false,
              backgroundColor: Colors.transparent,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.paddingOf(context).top + 16,
                    left: 20,
                    right: 20,
                    bottom: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_month_rounded, color: AppColors.carbs, size: 28),
                          12.0.wGap,
                          Text(
                            AppStrings.mealPlan,
                            style: context.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Calendar
            SliverToBoxAdapter(
              child: HorizontalCalendar(
                selectedDate: _selectedDate,
                onDateSelected: (date) {
                  setState(() => _selectedDate = date);
                  context.read<MealPlanBloc>().add(LoadMealPlan(date));
                },
              ),
            ),
            SliverToBoxAdapter(child: 20.0.hGap),

            // Selected date header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AminoDateUtils.isToday(_selectedDate)
                          ? 'Today'
                          : AminoDateUtils.formatDateShort(_selectedDate),
                      style: context.textTheme.headlineMedium,
                    ),
                    BouncyTap(
                      onTap: () => _showAddPlannedMeal(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.add_rounded, color: AppColors.primary, size: 18),
                            4.0.wGap,
                            const Text(
                              'Add',
                              style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(child: 12.0.hGap),

            // Meals list
            if (state is MealPlanLoaded) ...[
              _buildMealsList(context, state),
            ] else if (state is MealPlanLoading) ...[
              const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
              ),
            ],

            SliverToBoxAdapter(child: 100.0.hGap),
          ],
        );
      },
    );
  }

  Widget _buildMealsList(BuildContext context, MealPlanLoaded state) {
    final dateKey = AminoDateUtils.dateOnly(_selectedDate);
    final meals = state.weekPlan[dateKey] ?? [];

    if (meals.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.event_note_rounded, size: 48, color: AppColors.textTertiary.withValues(alpha: 0.4)),
              16.0.hGap,
              Text('No meals planned', style: context.textTheme.titleMedium?.copyWith(color: AppColors.textTertiary)),
              4.0.hGap,
              Text('Tap + to add a planned meal', style: context.textTheme.bodySmall),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final meal = meals[index];
          return MealTile(
            meal: meal,
            onToggleConsumed: () {
              context.read<MealPlanBloc>().add(TogglePlannedMealConsumed(meal.id));
            },
            onDismiss: () {
              context.read<MealPlanBloc>().add(RemovePlannedMeal(meal.id));
            },
          ).animate().fadeIn(delay: Duration(milliseconds: 100 * index));
        },
        childCount: meals.length,
      ),
    );
  }

  void _showAddPlannedMeal(BuildContext context) {
    final nameController = TextEditingController();
    final calController = TextEditingController(text: '400');
    final proController = TextEditingController(text: '25');
    final carbController = TextEditingController(text: '40');
    final fibController = TextEditingController(text: '5');

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Plan a Meal',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (ctx, anim1, anim2) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Plan a Meal', style: context.textTheme.headlineMedium),
                          20.0.hGap,
                          _glassInput(nameController, 'Meal name', TextInputType.text),
                          16.0.hGap,
                          Row(
                            children: [
                              Expanded(child: _glassInput(calController, 'Cal', TextInputType.number)),
                              8.0.wGap,
                              Expanded(child: _glassInput(proController, 'Pro', TextInputType.number)),
                            ],
                          ),
                          8.0.hGap,
                          Row(
                            children: [
                              Expanded(child: _glassInput(carbController, 'Carb', TextInputType.number)),
                              8.0.wGap,
                              Expanded(child: _glassInput(fibController, 'Fib', TextInputType.number)),
                            ],
                          ),
                          24.0.hGap,
                          Row(
                            children: [
                              Expanded(
                                child: TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text(AppStrings.cancel, style: TextStyle(color: AppColors.textSecondary)),
                                ),
                              ),
                              8.0.wGap,
                              Expanded(
                                child: BouncyTap(
                                  onTap: () {
                                    final name = nameController.text.trim();
                                    if (name.isEmpty) return;

                                    final meal = MealEntry(
                                      id: const Uuid().v4(),
                                      timestamp: DateTime(
                                        _selectedDate.year,
                                        _selectedDate.month,
                                        _selectedDate.day,
                                        12,
                                      ),
                                      calories: double.tryParse(calController.text) ?? 0,
                                      protein: double.tryParse(proController.text) ?? 0,
                                      carbs: double.tryParse(carbController.text) ?? 0,
                                      fiber: double.tryParse(fibController.text) ?? 0,
                                      foodItems: [name],
                                      isPlanned: true,
                                    );

                                    context.read<MealPlanBloc>().add(AddPlannedMeal(meal));
                                    Navigator.pop(ctx);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.primaryGradient,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      AppStrings.save,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: AppColors.background, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
      },
    );
  }

  Widget _glassInput(TextEditingController controller, String label, TextInputType type) {
    return TextField(
      controller: controller,
      keyboardType: type,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textTertiary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        fillColor: AppColors.glass,
        filled: true,
      ),
    );
  }
}
