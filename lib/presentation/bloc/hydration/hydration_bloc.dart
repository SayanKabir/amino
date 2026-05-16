import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amino/domain/repositories/hydration_repository.dart';
import 'package:amino/presentation/bloc/hydration/hydration_event.dart';
import 'package:amino/presentation/bloc/hydration/hydration_state.dart';

class HydrationBloc extends Bloc<HydrationEvent, HydrationState> {
  final HydrationRepository _repository;
  DateTime _currentDate = DateTime.now();

  HydrationBloc({required HydrationRepository repository})
      : _repository = repository,
        super(HydrationInitial()) {
    on<LoadHydration>(_onLoad);
    on<AddWater>(_onAddWater);
    on<ResetHydration>(_onReset);
    on<UpdateWaterGoal>(_onUpdateGoal);
  }

  Future<void> _onLoad(
    LoadHydration event,
    Emitter<HydrationState> emit,
  ) async {
    try {
      _currentDate = event.date;
      final log = await _repository.getDailyLog(event.date);
      final goal = await _repository.getWaterGoal();
      final pct = goal > 0 ? (log.waterIntakeMl / goal).clamp(0.0, 1.0) : 0.0;

      emit(HydrationLoaded(
        currentMl: log.waterIntakeMl,
        goalMl: goal,
        percentage: pct,
      ));
    } catch (e) {
      emit(HydrationError(e.toString()));
    }
  }

  Future<void> _onAddWater(
    AddWater event,
    Emitter<HydrationState> emit,
  ) async {
    try {
      await _repository.addWater(_currentDate, event.ml);
      add(LoadHydration(_currentDate));
    } catch (e) {
      emit(HydrationError(e.toString()));
    }
  }

  Future<void> _onReset(
    ResetHydration event,
    Emitter<HydrationState> emit,
  ) async {
    try {
      await _repository.resetWater(_currentDate);
      add(LoadHydration(_currentDate));
    } catch (e) {
      emit(HydrationError(e.toString()));
    }
  }

  Future<void> _onUpdateGoal(
    UpdateWaterGoal event,
    Emitter<HydrationState> emit,
  ) async {
    try {
      await _repository.updateWaterGoal(event.goalMl);
      add(LoadHydration(_currentDate));
    } catch (e) {
      emit(HydrationError(e.toString()));
    }
  }
}
