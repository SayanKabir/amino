import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amino/core/constants/app_colors.dart';
import 'package:amino/core/constants/app_strings.dart';
import 'package:amino/core/utils/extensions.dart';
import 'package:amino/data/services/camera_service.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_bloc.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_event.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_state.dart';
import 'package:amino/presentation/screens/nutrition/custom_camera_screen.dart';
import 'package:amino/presentation/widgets/glass_card.dart';
import 'package:amino/presentation/widgets/bouncy_tap.dart';


class AiScanScreen extends StatefulWidget {
  const AiScanScreen({super.key});

  @override
  State<AiScanScreen> createState() => _AiScanScreenState();
}

class _AiScanScreenState extends State<AiScanScreen> {
  final CameraService _cameraService = CameraService();
  Uint8List? _capturedImage;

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
        title: Text(AppStrings.scanMeal, style: context.textTheme.headlineMedium),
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
                if (_capturedImage != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.memory(
                      _capturedImage!,
                      height: 250,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  24.0.hGap,
                ],

                if (state is NutritionScanInProgress) ...[
                  _buildLoadingState(),
                ] else if (state is NutritionScanResult) ...[
                  _buildResultState(context, state),
                ] else if (state is NutritionError) ...[
                  _buildErrorState(context, state.message),
                ] else ...[
                  _buildCaptureButtons(context),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCaptureButtons(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.camera_alt_rounded,
          size: 80,
          color: AppColors.textTertiary.withValues(alpha: 0.3),
        ),
        16.0.hGap,
        Text(
          AppStrings.scanHint,
          style: context.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        32.0.hGap,
        BouncyTap(
          onTap: () => _capture(context, fromCamera: true),
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.camera_alt_rounded, color: AppColors.primary),
                12.0.wGap,
                Text('Take Photo', style: context.textTheme.titleLarge?.copyWith(color: AppColors.primary)),
              ],
            ),
          ),
        ),
        12.0.hGap,
        BouncyTap(
          onTap: () => _capture(context, fromCamera: false),
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.photo_library_rounded, color: AppColors.protein),
                12.0.wGap,
                Text('Choose from Gallery', style: context.textTheme.titleLarge?.copyWith(color: AppColors.protein)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: [
        const SizedBox(height: 40),
        SizedBox(
          width: 60,
          height: 60,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: AppColors.primary,
            backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          ),
        ),
        24.0.hGap,
        Text(
          AppStrings.analyzing,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildResultState(BuildContext context, NutritionScanResult state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.editBeforeSaving, style: context.textTheme.titleMedium),
        8.0.hGap,
        if (state.data.foodItems.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: state.data.foodItems.map((item) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(item, style: const TextStyle(color: AppColors.primary, fontSize: 13)),
              );
            }).toList(),
          ),
        20.0.hGap,
        Row(
          children: [
            Expanded(child: _buildMacroField('Cal', _calController, AppColors.calories)),
            8.0.wGap,
            Expanded(child: _buildMacroField('Pro', _proController, AppColors.protein)),
            8.0.wGap,
            Expanded(child: _buildMacroField('Carb', _carbController, AppColors.carbs)),
            8.0.wGap,
            Expanded(child: _buildMacroField('Fib', _fibController, AppColors.fiber)),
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

  Widget _buildMacroField(String label, TextEditingController controller, Color color) {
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

  Widget _buildErrorState(BuildContext context, String message) {
    return Column(
      children: [
        const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
        16.0.hGap,
        Text(message, style: context.textTheme.bodyMedium?.copyWith(color: AppColors.error)),
        24.0.hGap,
        ElevatedButton(onPressed: () => setState(() {}), child: const Text(AppStrings.retry)),
      ],
    );
  }

  Future<void> _capture(BuildContext context, {required bool fromCamera}) async {
    Uint8List? bytes;
    if (fromCamera) {
      bytes = await Navigator.push<Uint8List?>(
        context,
        MaterialPageRoute(builder: (_) => const CustomCameraScreen()),
      );
    } else {
      bytes = await _cameraService.pickFromGallery();
    }

    if (bytes != null && context.mounted) {
      setState(() => _capturedImage = bytes);
      context.read<NutritionBloc>().add(ScanMealImage(bytes));
    }
  }

  void _save(BuildContext context, NutritionScanResult state) {
    context.read<NutritionBloc>().add(SaveScannedMeal(
          calories: double.tryParse(_calController.text) ?? state.data.calories,
          protein: double.tryParse(_proController.text) ?? state.data.protein,
          carbs: double.tryParse(_carbController.text) ?? state.data.carbs,
          fiber: double.tryParse(_fibController.text) ?? state.data.fiber,
          foodItems: state.data.foodItems,
          imagePath: state.imagePath,
        ));
  }
}
