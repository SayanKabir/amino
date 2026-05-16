import 'package:equatable/equatable.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();
  @override
  List<Object?> get props => [];
}

class ChangeDashboardTab extends DashboardEvent {
  final int index;
  const ChangeDashboardTab(this.index);
  @override
  List<Object?> get props => [index];
}
