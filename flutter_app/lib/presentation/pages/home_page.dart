import 'package:flutter/material.dart';

import 'history_page.dart';
import 'scan_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DermaScan AI')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Skrining Awal Penyakit Kulit',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ambil foto area kulit, isi data singkat, lalu aplikasi akan '
              'menganalisis foto (CNN) dan data klinis (LightGBM) untuk '
              'memberikan prediksi awal.',
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScanPage()),
              ),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Mulai Skrining'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryPage()),
              ),
              icon: const Icon(Icons.history),
              label: const Text('Riwayat Pemeriksaan'),
            ),
            const Spacer(),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Hasil aplikasi ini hanya skrining awal dan bukan diagnosis '
                  'dokter. Jika ada keluhan, segera periksakan ke dokter.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
