"""Penggabungan hasil CNN (foto) dan LightGBM (data klinis)."""
import numpy as np

# urutan kelas harus sama dengan LabelEncoder (alfabet) dan urutan output CNN
CLASSES = ['akiec', 'bcc', 'bkl', 'df', 'mel', 'nv', 'vasc']

NAMA = {
    'akiec': 'Keratosis aktinik / karsinoma intraepitelial',
    'bcc': 'Karsinoma sel basal',
    'bkl': 'Lesi mirip keratosis jinak',
    'df': 'Dermatofibroma',
    'mel': 'Melanoma',
    'nv': 'Nevus melanositik (tahi lalat)',
    'vasc': 'Lesi vaskular',
}

SARAN = {
    'akiec': 'Lesi ini dapat bersifat pra-ganas. Sebaiknya periksakan ke dokter spesialis kulit dan hindari paparan sinar matahari langsung.',
    'bcc': 'Lesi ini dapat mengarah ke kanker kulit. Segera periksakan ke dokter spesialis kulit untuk pemeriksaan lebih lanjut.',
    'bkl': 'Umumnya lesi jinak. Pantau perubahan bentuk, warna, dan ukuran, dan periksakan ke dokter bila berubah.',
    'df': 'Umumnya lesi jinak. Pantau perubahannya dan periksakan ke dokter bila membesar, nyeri, atau berdarah.',
    'mel': 'Hasil ini mengarah ke kemungkinan melanoma. Segera periksakan ke dokter spesialis kulit, jangan menunda.',
    'nv': 'Umumnya tahi lalat yang jinak. Tetap pantau perubahan bentuk, warna, dan ukuran, dan periksakan ke dokter bila berubah.',
    'vasc': 'Umumnya terkait pembuluh darah dan sering jinak. Periksakan ke dokter bila membesar atau berdarah.',
}

CATATAN = 'Hasil ini hanya skrining awal dan bukan diagnosis dokter.'


def fuse(p_tab, p_cnn=None, w_cnn=0.7):
    """Rata-rata berbobot probabilitas. Tanpa foto, hanya data klinis yang dipakai."""
    p_tab = np.asarray(p_tab, dtype=float)
    if p_cnn is None:
        return p_tab
    p = w_cnn * np.asarray(p_cnn, dtype=float) + (1 - w_cnn) * p_tab
    return p / p.sum()


def _top(p):
    i = int(np.argmax(p))
    return CLASSES[i], round(float(p[i]) * 100, 2)


def build_response(p_tab, p_cnn=None, w_cnn=0.7):
    p = fuse(p_tab, p_cnn, w_cnn)
    kode, yakin = _top(p)
    tab_kode, tab_yakin = _top(p_tab)

    cnn = None
    if p_cnn is not None:
        c_kode, c_yakin = _top(p_cnn)
        cnn = {'prediksi': c_kode, 'keyakinan': c_yakin}

    saran = SARAN[kode]
    if yakin < 50:
        saran += ' Tingkat keyakinan hasil ini rendah, sebaiknya tetap periksa ke dokter.'

    return {
        'prediksi': kode,
        'nama_kelas': NAMA[kode],
        'keyakinan': yakin,
        'probabilitas': {c: round(float(v) * 100, 2) for c, v in zip(CLASSES, p)},
        'gunakan_gambar': p_cnn is not None,
        'cnn': cnn,
        'tabular': {'prediksi': tab_kode, 'keyakinan': tab_yakin},
        'saran': saran,
        'catatan': CATATAN,
    }
