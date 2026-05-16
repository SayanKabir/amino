import 'package:equatable/equatable.dart';

abstract class HydrationState extends Equatable {
  const HydrationState();
  @override
  List<Object?> get props => [];
}

class HydrationInitial extends HydrationState {}

class HydrationLoaded extends HydrationState {
  final int currentMl;
  final int goalMl;
  final double percentage;

  const HydrationLoaded({
    required this.currentMl,
    required this.goalMl,
    required this.percentage,
  });

  @override
  List<Object?> get props => [currentMl, goalMl, percentage];
}

class HydrationError extends HydrationState {
  final String message;
  const HydrationError(this.message);
  @override
  List<Object?> get props => [message];
}
