import 'dart:io';

import '../entities/patient_data.dart';
import '../entities/screening_result.dart';
import '../repositories/screening_repository.dart';

class AnalyzeSkin {
  final ScreeningRepository repository;
  AnalyzeSkin(this.repository);

  Future<ScreeningResult> call(PatientData patient, File image) {
    return repository.analyze(patient, image);
  }
}
