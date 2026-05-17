import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/preference_model.dart';
import '../../domain/repositories/job_repository.dart';

// Events
abstract class PreferencesEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadPreferences extends PreferencesEvent {}

class UpdatePreferences extends PreferencesEvent {
  final PreferenceModel preferences;
  UpdatePreferences(this.preferences);

  @override
  List<Object?> get props => [preferences];
}

// States
abstract class PreferencesState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PreferencesInitial extends PreferencesState {}

class PreferencesLoading extends PreferencesState {}

class PreferencesLoaded extends PreferencesState {
  final PreferenceModel preferences;
  PreferencesLoaded(this.preferences);

  @override
  List<Object?> get props => [preferences];
}

class PreferencesError extends PreferencesState {
  final String message;
  PreferencesError(this.message);

  @override
  List<Object?> get props => [message];
}

class PreferencesUpdateSuccess extends PreferencesState {}

// Bloc
class PreferencesBloc extends Bloc<PreferencesEvent, PreferencesState> {
  final JobRepository repository;

  PreferencesBloc({required this.repository}) : super(PreferencesInitial()) {
    on<LoadPreferences>((event, emit) async {
      print("🔄 Bloc: Loading Preferences...");
      emit(PreferencesLoading());
      try {
        final preferences = await repository.getMyPreferences();
        print("✅ Bloc: Preferences Loaded");
        emit(PreferencesLoaded(preferences));
      } catch (e) {
        print("❌ Bloc: Load Error: $e");
        emit(PreferencesError(e.toString()));
      }
    });

    on<UpdatePreferences>((event, emit) async {
      print("🔄 Bloc: Updating Preferences...");
      emit(PreferencesLoading());
      try {
        await repository.updatePreferences(event.preferences);
        print("✅ Bloc: Update Success");
        emit(PreferencesUpdateSuccess());
        add(LoadPreferences());
      } catch (e) {
        print("❌ Bloc: Update Error: $e");
        emit(PreferencesError(e.toString()));
      }
    });
  }
}
