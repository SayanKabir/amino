import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amino/presentation/bloc/dashboard/dashboard_event.dart';
import 'package:amino/presentation/bloc/dashboard/dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(const DashboardState()) {
    on<ChangeDashboardTab>((event, emit) {
      emit(DashboardState(currentIndex: event.index));
    });
  }
}
