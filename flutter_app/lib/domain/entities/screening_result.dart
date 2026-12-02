import 'package:equatable/equatable.dart';

class ScreeningResult extends Equatable {
  final String diseaseCode;
  final String diseaseName;
  final double confidence; // 0 - 100
  final Map<String, double> probabilities; // kode kelas -> persen
  final bool usedImage;
  final String? cnnCode;
  final double? cnnConfidence;
  final String tabularCode;
  final double tabularConfidence;
  final String advice;
  final String disclaimer;

  const ScreeningResult({
    required this.diseaseCode,
    required this.diseaseName,
    required this.confidence,
    required this.probabilities,
    required this.usedImage,
    required this.cnnCode,
    required this.cnnConfidence,
    required this.tabularCode,
    required this.tabularConfidence,
    required this.advice,
    required this.disclaimer,
  });

  @override
  List<Object?> get props => [diseaseCode, confidence, usedImage, tabularCode];
}
