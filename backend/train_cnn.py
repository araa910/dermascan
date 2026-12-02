"""Melatih CNN MobileNetV2 (transfer learning) untuk foto HAM10000.

Siapkan: HAM10000_metadata.csv dan folder gambar HAM10000 (part 1 dan part 2).
Urutan kelas alfabet (akiec, bcc, bkl, df, mel, nv, vasc) sama dengan model LightGBM.
Pembagian data memakai StratifiedGroupKFold per lesion_id seperti pada laporan.
"""
import os

import numpy as np
import pandas as pd
import tensorflow as tf
from sklearn.metrics import f1_score
from sklearn.model_selection import StratifiedGroupKFold
from sklearn.preprocessing import LabelEncoder
from sklearn.utils.class_weight import compute_class_weight

IMG_DIRS = ['HAM10000_images_part_1', 'HAM10000_images_part_2']
SIZE = 224
BATCH = 32

df = pd.read_csv('HAM10000_metadata.csv')


def cari_path(image_id):
    for d in IMG_DIRS:
        p = os.path.join(d, image_id + '.jpg')
        if os.path.exists(p):
            return p
    return None


df['path'] = df['image_id'].map(cari_path)
df = df.dropna(subset=['path']).reset_index(drop=True)

le = LabelEncoder()
y = le.fit_transform(df['dx'])
print(list(le.classes_))

sgkf = StratifiedGroupKFold(n_splits=5, shuffle=True, random_state=42)
train_idx, test_idx = next(iter(sgkf.split(df, y, df['lesion_id'])))


def muat(path, label, training):
    img = tf.io.decode_jpeg(tf.io.read_file(path), channels=3)
    img = tf.image.resize(img, (SIZE, SIZE))
    if training:
        img = tf.image.random_flip_left_right(img)
        img = tf.image.random_flip_up_down(img)
        img = tf.image.random_brightness(img, 0.1)
    img = tf.keras.applications.mobilenet_v2.preprocess_input(img)
    return img, label


def dataset(idx, training):
    ds = tf.data.Dataset.from_tensor_slices((df['path'].values[idx], y[idx]))
    if training:
        ds = ds.shuffle(2000, seed=42)
    ds = ds.map(lambda p, l: muat(p, l, training), num_parallel_calls=tf.data.AUTOTUNE)
    return ds.batch(BATCH).prefetch(tf.data.AUTOTUNE)


ds_train, ds_test = dataset(train_idx, True), dataset(test_idx, False)

bobot = compute_class_weight('balanced', classes=np.unique(y[train_idx]), y=y[train_idx])
class_weight = dict(enumerate(bobot))

base = tf.keras.applications.MobileNetV2(
    input_shape=(SIZE, SIZE, 3), include_top=False, weights='imagenet', pooling='avg')
base.trainable = False
model = tf.keras.Sequential([
    base,
    tf.keras.layers.Dropout(0.3),
    tf.keras.layers.Dense(len(le.classes_), activation='softmax'),
])

# tahap 1: latih lapisan akhir saja
model.compile(optimizer=tf.keras.optimizers.Adam(1e-3),
              loss='sparse_categorical_crossentropy', metrics=['accuracy'])
model.fit(ds_train, validation_data=ds_test, epochs=5, class_weight=class_weight)

# tahap 2: fine-tuning sebagian lapisan MobileNetV2
base.trainable = True
for layer in base.layers[:-30]:
    layer.trainable = False
model.compile(optimizer=tf.keras.optimizers.Adam(1e-5),
              loss='sparse_categorical_crossentropy', metrics=['accuracy'])
model.fit(ds_train, validation_data=ds_test, epochs=10, class_weight=class_weight)

pred = np.argmax(model.predict(ds_test), axis=1)
print('F1 macro data uji:', f1_score(y[test_idx], pred, average='macro'))

model.save('cnn_mobilenetv2.keras')
