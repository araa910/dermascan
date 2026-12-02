import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants.dart';
import '../../domain/entities/patient_data.dart';
import '../cubit/screening_cubit.dart';
import 'result_page.dart';

/// Halaman scan: ambil foto kulit (kamera/galeri) + isi data klinis.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _picker = ImagePicker();

  File? _image;
  String _sex = 'male';
  String _localization = 'back';

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1280,
      );
      if (picked != null) {
        setState(() => _image = File(picked.path));
      }
    } catch (_) {
      if (!mounted) return;
      _showMessage('Kamera atau galeri tidak dapat dibuka. Periksa izin aplikasi.');
    }
  }

  void _analyze() {
    if (_image == null) {
      _showMessage('Ambil foto atau pilih dari galeri terlebih dahulu.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    context.read<ScreeningCubit>().analyze(
          PatientData(
            age: int.parse(_ageController.text.trim()),
            sex: _sex,
            localization: _localization,
          ),
          _image!,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScreeningCubit, ScreeningState>(
      listener: (context, state) {
        if (state is ScreeningSuccess) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ResultPage(
                result: state.result,
                imagePath: state.imagePath,
              ),
            ),
          );
          context.read<ScreeningCubit>().reset();
        } else if (state is ScreeningFailure) {
          _showMessage(state.message);
        }
      },
      builder: (context, state) {
        final loading = state is ScreeningLoading;
        return Scaffold(
          appBar: AppBar(title: const Text('Skrining Kulit')),
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildPreview(),
                      const SizedBox(height: 4),
                      const Text(
                        'Pastikan area kulit terlihat jelas, fokus, dan cukup cahaya.',
                        style: TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed:
                                  loading ? null : () => _pickImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('Kamera'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed:
                                  loading ? null : () => _pickImage(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library),
                              label: const Text('Galeri'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Usia (tahun)',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final age = int.tryParse((v ?? '').trim());
                          if (age == null) return 'Usia harus diisi dengan angka';
                          if (age < 0 || age > 120) return 'Usia harus 0 sampai 120';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _sex,
                        decoration: const InputDecoration(
                          labelText: 'Jenis kelamin',
                          border: OutlineInputBorder(),
                        ),
                        items: AppConstants.sexLabels.entries
                            .map((e) => DropdownMenuItem(
                                  value: e.key,
                                  child: Text(e.value),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _sex = v ?? _sex),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _localization,
                        decoration: const InputDecoration(
                          labelText: 'Lokasi lesi pada tubuh',
                          border: OutlineInputBorder(),
                        ),
                        items: AppConstants.localizationLabels.entries
                            .map((e) => DropdownMenuItem(
                                  value: e.key,
                                  child: Text(e.value),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _localization = v ?? _localization),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: loading ? null : _analyze,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text('Analisis Sekarang'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (loading)
                Container(
                  color: Colors.black38,
                  child: const Center(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Menganalisis foto dan data...'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreview() {
    return Container(
      height: 240,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: _image == null
          ? const Center(child: Text('Belum ada foto'))
          : ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(_image!, fit: BoxFit.cover, width: double.infinity),
            ),
    );
  }
}
