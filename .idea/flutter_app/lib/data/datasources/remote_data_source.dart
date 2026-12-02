import 'dart:io';

import 'package:dio/dio.dart';

import '../../domain/entities/patient_data.dart';

class RemoteDataSource {
  final Dio dio;
  RemoteDataSource(this.dio);

  /// Mengirim foto kulit dan data klinis ke server FastAPI.
  Future<Map<String, dynamic>> predict({
    required PatientData patient,
    required File image,
  }) async {
    final form = FormData.fromMap({
      'age': patient.age,
      'sex': patient.sex,
      'localization': patient.localization,
      'file': await MultipartFile.fromFile(
        image.path,
        filename: image.path.split(Platform.pathSeparator).last,
      ),
    });

    final response = await dio.post('/predict', data: form);
    return Map<String, dynamic>.from(response.data as Map);
  }
}
