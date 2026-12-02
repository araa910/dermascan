import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../domain/entities/screening_result.dart';

class ResultPage extends StatelessWidget {
  final ScreeningResult result;
  final String? imagePath;

  const ResultPage({super.key, required this.result, this.imagePath});

  String _nama(String code) => AppConstants.diseaseNames[code] ?? code;

  @override
  Widget build(BuildContext context) {
    final sorted = result.probabilities.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Skrining')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (imagePath != null && File(imagePath!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(imagePath!),
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Prediksi', style: TextStyle(fontSize: 12)),
                  Text(
                    result.diseaseName,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text('Tingkat keyakinan: ${result.confidence.toStringAsFixed(1)}%'),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(value: result.confidence / 100),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Peluang tiap kelas',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  for (final e in sorted)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text(_nama(e.key))),
                              Text('${e.value.toStringAsFixed(1)}%'),
                            ],
                          ),
                          LinearProgressIndicator(value: e.value / 100),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rincian analisis',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(result.usedImage && result.cnnCode != null
                      ? 'Analisis foto (CNN): ${_nama(result.cnnCode!)} '
                          '(${result.cnnConfidence?.toStringAsFixed(1)}%)'
                      : 'Analisis foto (CNN): tidak digunakan'),
                  const SizedBox(height: 4),
                  Text('Analisis data klinis (LightGBM): ${_nama(result.tabularCode)} '
                      '(${result.tabularConfidence.toStringAsFixed(1)}%)'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Saran awal',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(result.advice),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(result.disclaimer,
              style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }
}
