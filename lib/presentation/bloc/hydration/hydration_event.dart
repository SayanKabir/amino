import 'package:equatable/equatable.dart';

abstract class HydrationEvent extends Equatable {
  const HydrationEvent();
  @override
  List<Object?> get props => [];
}

class LoadHydration extends HydrationEvent {
  final DateTime date;
  const LoadHydration(this.date);
  @override
  List<Object?> get props => [date];
}

class AddWater extends HydrationEvent {
  final int ml;
  const AddWater(this.ml);
  @override
  List<Object?> get props => [ml];
}

class ResetHydration extends HydrationEvent {}

class UpdateWaterGoal extends HydrationEvent {
  final int goalMl;
  const UpdateWaterGoal(this.goalMl);
  @override
  List<Object?> get props => [goalMl];
}
