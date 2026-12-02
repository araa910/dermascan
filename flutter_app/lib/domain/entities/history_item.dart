import 'package:equatable/equatable.dart';

import 'patient_data.dart';
import 'screening_result.dart';

class HistoryItem extends Equatable {
  final int id;
  final String? imagePath;
  final PatientData patient;
  final ScreeningResult result;
  final DateTime createdAt;

  const HistoryItem({
    required this.id,
    required this.imagePath,
    required this.patient,
    required this.result,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id];
}
