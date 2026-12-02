import 'package:flutter_test/flutter_test.dart';

import 'package:dermascan_ai/data/models/screening_result_model.dart';

void main() {
  test('ScreeningResultModel membaca JSON dari server', () {
    final json = {
      'prediksi': 'mel',
      'nama_kelas': 'Melanoma',
      'keyakinan': 52.9,
      'probabilitas': {'mel': 52.9, 'nv': 30.1},
      'gunakan_gambar': true,
      'cnn': {'prediksi': 'mel', 'keyakinan': 70.0},
      'tabular': {'prediksi': 'nv', 'keyakinan': 60.0},
      'saran': 'Periksakan ke dokter.',
      'catatan': 'Bukan diagnosis dokter.',
    };

    final result = ScreeningResultModel.fromJson(json);

    expect(result.diseaseCode, 'mel');
    expect(result.usedImage, true);
    expect(result.probabilities['mel'], 52.9);
    expect(result.cnnCode, 'mel');
    expect(result.tabularCode, 'nv');
  });
}
