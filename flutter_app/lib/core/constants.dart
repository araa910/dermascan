class AppConstants {
  // Emulator Android memakai 10.0.2.2 untuk mengakses laptop.
  // HP asli: ganti dengan IP laptop di WiFi yang sama, contoh http://192.168.1.10:8000
  static const String baseUrl = 'http://10.0.2.2:8000';

  static const Map<String, String> sexLabels = {
    'male': 'Laki-laki',
    'female': 'Perempuan',
    'unknown': 'Tidak diketahui',
  };

  static const Map<String, String> localizationLabels = {
    'abdomen': 'Perut',
    'acral': 'Telapak tangan/kaki (acral)',
    'back': 'Punggung',
    'chest': 'Dada',
    'ear': 'Telinga',
    'face': 'Wajah',
    'foot': 'Kaki',
    'genital': 'Area kelamin',
    'hand': 'Tangan',
    'lower extremity': 'Tungkai bawah',
    'neck': 'Leher',
    'scalp': 'Kulit kepala',
    'trunk': 'Badan',
    'unknown': 'Tidak diketahui',
    'upper extremity': 'Lengan',
  };

  static const Map<String, String> diseaseNames = {
    'akiec': 'Keratosis aktinik / karsinoma intraepitelial',
    'bcc': 'Karsinoma sel basal',
    'bkl': 'Lesi mirip keratosis jinak',
    'df': 'Dermatofibroma',
    'mel': 'Melanoma',
    'nv': 'Nevus melanositik (tahi lalat)',
    'vasc': 'Lesi vaskular',
  };
}
