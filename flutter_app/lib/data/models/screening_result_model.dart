import '../../domain/entities/screening_result.dart';

/// Model hasil skrining. Bentuk JSON sama dengan respons API FastAPI,
/// sehingga JSON yang sama juga dipakai untuk disimpan di SQLite.
class ScreeningResultModel extends ScreeningResult {
  final Map<String, dynamic> raw;

  const ScreeningResultModel({
    required super.diseaseCode,
    required super.diseaseName,
    required super.confidence,
    required super.probabilities,
    required super.usedImage,
    required super.cnnCode,
    required super.cnnConfidence,
    required super.tabularCode,
    required super.tabularConfidence,
    required super.advice,
    required super.disclaimer,
    required this.raw,
  });

  factory ScreeningResultModel.fromJson(Map<String, dynamic> json) {
    final probs = (json['probabilitas'] as Map).map(
      (key, value) => MapEntry(key.toString(), (value as num).toDouble()),
    );
    final cnn = json['cnn'] == null
        ? null
        : Map<String, dynamic>.from(json['cnn'] as Map);
    final tab = Map<String, dynamic>.from(json['tabular'] as Map);

    return ScreeningResultModel(
      diseaseCode: json['prediksi'] as String,
      diseaseName: json['nama_kelas'] as String,
      confidence: (json['keyakinan'] as num).toDouble(),
      probabilities: probs,
      usedImage: json['gunakan_gambar'] as bool,
      cnnCode: cnn?['prediksi'] as String?,
      cnnConfidence: (cnn?['keyakinan'] as num?)?.toDouble(),
      tabularCode: tab['prediksi'] as String,
      tabularConfidence: (tab['keyakinan'] as num).toDouble(),
      advice: json['saran'] as String,
      disclaimer: json['catatan'] as String,
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => raw;
}
