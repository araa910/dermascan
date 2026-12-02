import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/patient_data.dart';
import '../../domain/entities/screening_result.dart';
import '../../domain/usecases/analyze_skin.dart';

abstract class ScreeningState extends Equatable {
  const ScreeningState();
  @override
  List<Object?> get props => [];
}

class ScreeningInitial extends ScreeningState {
  const ScreeningInitial();
}

class ScreeningLoading extends ScreeningState {
  const ScreeningLoading();
}

class ScreeningSuccess extends ScreeningState {
  final ScreeningResult result;
  final String imagePath;
  const ScreeningSuccess(this.result, this.imagePath);
  @override
  List<Object?> get props => [result, imagePath];
}

class ScreeningFailure extends ScreeningState {
  final String message;
  const ScreeningFailure(this.message);
  @override
  List<Object?> get props => [message];
}

class ScreeningCubit extends Cubit<ScreeningState> {
  final AnalyzeSkin analyzeSkin;
  ScreeningCubit(this.analyzeSkin) : super(const ScreeningInitial());

  Future<void> analyze(PatientData patient, File image) async {
    emit(const ScreeningLoading());
    try {
      final result = await analyzeSkin(patient, image);
      emit(ScreeningSuccess(result, image.path));
    } catch (e) {
      emit(ScreeningFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  void reset() => emit(const ScreeningInitial());
}
