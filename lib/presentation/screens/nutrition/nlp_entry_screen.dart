

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amino/core/constants/app_colors.dart';
import 'package:amino/core/constants/app_strings.dart';
import 'package:amino/core/utils/extensions.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_bloc.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_event.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_state.dart';
import 'package:amino/presentation/widgets/glass_card.dart';
import 'package:amino/presentation/widgets/bouncy_tap.dart';

class NlpEntryScreen extends StatefulWidget {
  const NlpEntryScreen({super.key});

  @override
  State<NlpEntryScreen> createState() => _NlpEntryScreenState();
}

class _NlpEntryScreenState extends State<NlpEntryScreen> {
  final _textController = TextEditingController();
  late TextEditingController _calController;
  late TextEditingController _proController;
  late TextEditingController _carbController;
  late TextEditingController _fibController;

  @override
  void initState() {
    super.initState();
    _calController = TextEditingController();
    _proController = TextEditingController();
    _carbController = TextEditingController();
    _fibController = TextEditingController();
    // Clear any leftover scan state so we start fresh
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NutritionBloc>().add(const ResetScanState());
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _calController.dispose();
    _proController.dispose();
    _carbController.dispose();
    _fibController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppStrings.logMeal, style: context.textTheme.headlineMedium),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<NutritionBloc, NutritionState>(
        listener: (context, state) {
          if (state is NutritionScanResult) {
            _calController.text = state.data.calories.toStringAsFixed(0);
            _proController.text = state.data.protein.toStringAsFixed(1);
            _carbController.text = state.data.carbs.toStringAsFixed(1);
            _fibController.text = state.data.fiber.toStringAsFixed(1);
          }
          if (state is NutritionLoaded) {
            Navigator.pop(context);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Describe what you ate',
                  style: context.textTheme.headlineSmall,
                ),
                8.0.hGap,
                Text(
                  'Our AI will estimate the nutritional values',
                  style: context.textTheme.bodySmall,
                ),
                24.0.hGap,
                TextField(
                  controller: _textController,
                  maxLines: 3,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
                  decoration: InputDecoration(
                    hintText: AppStrings.nlpHint,
                    hintStyle: const TextStyle(color: AppColors.textTertiary),
                    contentPadding: const EdgeInsets.all(16),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.glassBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    fillColor: AppColors.glass,
                    filled: true,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                      onPressed: () => _parse(context),
                    ),
                  ),
                  onSubmitted: (_) => _parse(context),
                ),
                24.0.hGap,

                if (state is NutritionScanInProgress) ...[
                  Center(
                    child: Column(
                      children: [
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppColors.protein,
                            backgroundColor: AppColors.protein.withValues(alpha: 0.12),
                          ),
                        ),
                        16.0.hGap,
                        Text(AppStrings.parsing, style: context.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ] else if (state is NutritionScanResult) ...[
                  _buildResults(context, state),
                ] else if (state is NutritionError) ...[
                  GlassCard(
                    borderColor: AppColors.error.withValues(alpha: 0.3),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.error),
                        12.0.wGap,
                        Expanded(
                          child: Text(
                            state.message,
                            style: context.textTheme.bodyMedium?.copyWith(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Quick suggestions
                if (state is! NutritionScanResult && state is! NutritionScanInProgress) ...[
                  32.0.hGap,
                  Text('Quick examples', style: context.textTheme.titleSmall),
                  12.0.hGap,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _suggestionChip('2 eggs and toast'),
                      _suggestionChip('Chicken salad'),
                      _suggestionChip('Oatmeal with banana'),
                      _suggestionChip('Rice and dal'),
                      _suggestionChip('Protein shake'),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _suggestionChip(String text) {
    return BouncyTap(
      onTap: () {
        _textController.text = text;
        _parse(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.glass,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Text(
          text,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context, NutritionScanResult state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (state.data.foodItems.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: state.data.foodItems.map((item) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.protein.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(item, style: const TextStyle(color: AppColors.protein, fontSize: 13)),
              );
            }).toList(),
          ),
          16.0.hGap,
        ],
        Row(
          children: [
            Expanded(child: _macroField('Cal', _calController, AppColors.calories)),
            8.0.wGap,
            Expanded(child: _macroField('Pro', _proController, AppColors.protein)),
            8.0.wGap,
            Expanded(child: _macroField('Carb', _carbController, AppColors.carbs)),
            8.0.wGap,
            Expanded(child: _macroField('Fib', _fibController, AppColors.fiber)),
          ],
        ),
        24.0.hGap,
        SizedBox(
          width: double.infinity,
          child: BouncyTap(
            onTap: () => _save(context, state),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Save Meal',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.background, fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _macroField(String label, TextEditingController controller, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        8.0.hGap,
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.glassBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: color),
            ),
            fillColor: AppColors.glass,
            filled: true,
          ),
        ),
      ],
    );
  }

  void _parse(BuildContext context) {
    final text = _textController.text.trim();
    if (text.isNotEmpty) {
      context.read<NutritionBloc>().add(ParseMealText(text));
    }
  }

  void _save(BuildContext context, NutritionScanResult state) {
    context.read<NutritionBloc>().add(SaveScannedMeal(
          calories: double.tryParse(_calController.text) ?? state.data.calories,
          protein: double.tryParse(_proController.text) ?? state.data.protein,
          carbs: double.tryParse(_carbController.text) ?? state.data.carbs,
          fiber: double.tryParse(_fibController.text) ?? state.data.fiber,
          foodItems: state.data.foodItems,
          rawText: _textController.text,
        ));
  }
}
