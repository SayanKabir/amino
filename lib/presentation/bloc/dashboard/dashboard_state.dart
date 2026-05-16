import 'package:equatable/equatable.dart';

class DashboardState extends Equatable {
  final int currentIndex;
  const DashboardState({this.currentIndex = 0});
  @override
  List<Object?> get props => [currentIndex];
}
