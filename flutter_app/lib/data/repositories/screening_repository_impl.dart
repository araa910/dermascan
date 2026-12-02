import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import '../../domain/entities/history_item.dart';
import '../../domain/entities/patient_data.dart';
import '../../domain/entities/screening_result.dart';
import '../../domain/repositories/screening_repository.dart';
import '../datasources/local_data_source.dart';
import '../datasources/remote_data_source.dart';
import '../models/screening_result_model.dart';

class ScreeningRepositoryImpl implements ScreeningRepository {
  final RemoteDataSource remote;
  final LocalDataSource local;

  ScreeningRepositoryImpl({required this.remote, required this.local});

  @override
  Future<ScreeningResult> analyze(PatientData patient, File image) async {
    try {
      final json = await remote.predict(patient: patient, image: image);
      final result = ScreeningResultModel.fromJson(json);

      final savedPath = await local.saveImage(image);
      await local.insert(
        imagePath: savedPath,
        patient: patient,
        diseaseCode: result.diseaseCode,
        confidence: result.confidence,
        advice: result.advice,
        resultJson: result.toJson(),
      );
      return result;
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  @override
  Future<List<HistoryItem>> getHistory() async {
    final rows = await local.getAll();
    return rows.map((r) {
      return HistoryItem(
        id: r['id'] as int,
        imagePath: r['image_path'] as String?,
        patient: PatientData.fromJson(
          jsonDecode(r['symptoms_json'] as String) as Map<String, dynamic>,
        ),
        result: ScreeningResultModel.fromJson(
          jsonDecode(r['result_json'] as String) as Map<String, dynamic>,
        ),
        createdAt: DateTime.parse(r['created_at'] as String),
      );
    }).toList();
  }

  @override
  Future<void> deleteHistory(int id) => local.delete(id);

  String _pesanError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return 'Tidak dapat terhubung ke server. Periksa koneksi dan alamat server.';
      case DioExceptionType.badResponse:
        if (e.response?.statusCode == 422) {
          return 'Data yang dikirim tidak valid.';
        }
        return 'Server mengalami masalah (kode ${e.response?.statusCode}).';
      default:
        return 'Terjadi kesalahan saat menghubungi server.';
    }
  }
}
