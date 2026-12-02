import 'dart:io';

import '../entities/history_item.dart';
import '../entities/patient_data.dart';
import '../entities/screening_result.dart';

abstract class ScreeningRepository {
  Future<ScreeningResult> analyze(PatientData patient, File image);
  Future<List<HistoryItem>> getHistory();
  Future<void> deleteHistory(int id);
}
