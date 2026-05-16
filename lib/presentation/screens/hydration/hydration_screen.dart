

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:amino/core/constants/app_colors.dart';
import 'package:amino/core/constants/app_strings.dart';
import 'package:amino/core/utils/extensions.dart';
import 'package:amino/presentation/bloc/hydration/hydration_bloc.dart';
import 'package:amino/presentation/bloc/hydration/hydration_event.dart';
import 'package:amino/presentation/bloc/hydration/hydration_state.dart';
import 'package:amino/presentation/widgets/glass_card.dart';
import 'package:amino/presentation/widgets/fluid_fill_widget.dart';
import 'package:amino/presentation/widgets/bouncy_tap.dart';

class HydrationScreen extends StatelessWidget {
  const HydrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HydrationBloc, HydrationState>(
      builder: (context, state) {
        int currentMl = 0;
        int goalMl = 3000;
        double pct = 0;

        final screenWidth = MediaQuery.sizeOf(context).width;

        if (state is HydrationLoaded) {
          currentMl = state.currentMl;
          goalMl = state.goalMl;
          pct = state.percentage;
        }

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
                          const Icon(Icons.water_drop_rounded, color: AppColors.water, size: 28),
                          12.0.wGap,
                          Text(
                            AppStrings.hydration,
                            style: context.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: 20.0.hGap),

            // Water fill display
            SliverToBoxAdapter(
              child: Center(
                child: FluidFillWidget(
                  fillPercentage: pct,
                  currentMl: currentMl,
                  goalMl: goalMl,
                  width: screenWidth * 0.55,
                  height: screenWidth * 0.75,
                ).animate().fadeIn(duration: 600.milliseconds).scale(
                      begin: const Offset(0.9, 0.9),
                      curve: Curves.easeOutBack,
                    ),
              ),
            ),
            SliverToBoxAdapter(child: 32.0.hGap),

            // Progress text
            SliverToBoxAdapter(
              child: Center(
                child: Text(
                  '${(pct * 100).toInt()}% of daily goal',
                  style: context.textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ),
            SliverToBoxAdapter(child: 32.0.hGap),

            // Quick add buttons
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppStrings.addWater, style: context.textTheme.titleLarge),
                    16.0.hGap,
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(width: (screenWidth - 52) / 2, child: _waterButton(context, 150, '🥤')),
                        SizedBox(width: (screenWidth - 52) / 2, child: _waterButton(context, 250, '🥛')),
                        SizedBox(width: (screenWidth - 52) / 2, child: _waterButton(context, 500, '🍶')),
                        SizedBox(width: (screenWidth - 52) / 2, child: _waterButton(context, 750, '🫗')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(child: 24.0.hGap),

            // Reset button
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BouncyTap(
                  onTap: () {
                    context.read<HydrationBloc>().add(ResetHydration());
                  },
                  child: GlassCard(
                    padding: const EdgeInsets.all(14),
                    borderColor: AppColors.error.withValues(alpha: 0.2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.refresh_rounded, color: AppColors.error, size: 20),
                        8.0.wGap,
                        Text(
                          'Reset Today',
                          style: context.textTheme.titleMedium?.copyWith(color: AppColors.error),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: 100.0.hGap),
          ],
        );
      },
    );
  }

  Widget _waterButton(BuildContext context, int ml, String emoji) {
    return BouncyTap(
      onTap: () {
        context.read<HydrationBloc>().add(AddWater(ml));
      },
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            8.0.hGap,
            Text(
              '${ml}ml',
              style: const TextStyle(
                color: AppColors.water,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
