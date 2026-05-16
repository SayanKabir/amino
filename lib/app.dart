import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amino/core/constants/app_strings.dart';
import 'package:amino/core/theme/amino_theme.dart';
import 'package:amino/data/repositories/hydration_repository_impl.dart';
import 'package:amino/data/repositories/meal_plan_repository_impl.dart';
import 'package:amino/data/repositories/nutrition_repository_impl.dart';
import 'package:amino/data/repositories/user_preferences_repository_impl.dart';
import 'package:amino/data/services/gemini_api_service.dart';
import 'package:amino/data/services/hive_service.dart';
import 'package:amino/presentation/bloc/dashboard/dashboard_bloc.dart';
import 'package:amino/presentation/bloc/hydration/hydration_bloc.dart';
import 'package:amino/presentation/bloc/meal_plan/meal_plan_bloc.dart';
import 'package:amino/presentation/bloc/nutrition/nutrition_bloc.dart';
import 'package:amino/presentation/screens/dashboard/main_dashboard_screen.dart';

class AminoApp extends StatelessWidget {
  final HiveService hiveService;
  final GeminiApiService geminiService;

  const AminoApp({
    super.key,
    required this.hiveService,
    required this.geminiService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(
          create: (context) => NutritionRepositoryImpl(
            hiveService: hiveService,
            geminiService: geminiService,
          ),
        ),
        RepositoryProvider(
          create: (context) => HydrationRepositoryImpl(
            hiveService: hiveService,
          ),
        ),
        RepositoryProvider(
          create: (context) => MealPlanRepositoryImpl(
            hiveService: hiveService,
          ),
        ),
        RepositoryProvider(
          create: (context) => UserPreferencesRepositoryImpl(
            hiveService: hiveService,
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => DashboardBloc(),
          ),
          BlocProvider(
            create: (context) => NutritionBloc(
              repository: context.read<NutritionRepositoryImpl>(),
            ),
          ),
          BlocProvider(
            create: (context) => HydrationBloc(
              repository: context.read<HydrationRepositoryImpl>(),
            ),
          ),
          BlocProvider(
            create: (context) => MealPlanBloc(
              repository: context.read<MealPlanRepositoryImpl>(),
            ),
          ),
        ],
        child: MaterialApp(
          title: AppStrings.appName,
          theme: AminoTheme.dark,
          debugShowCheckedModeBanner: false,
          home: const MainDashboardScreen(),
        ),
      ),
    );
  }
}
