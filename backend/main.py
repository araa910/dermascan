"""Backend DermaScan AI (FastAPI).

Jalankan:  uvicorn main:app --host 0.0.0.0 --port 8000
File yang dibutuhkan di folder yang sama:
  model_lightgbm.joblib   (dari notebook Tugas Besar Kecerdasan Buatan)
  cnn_mobilenetv2.keras   (dari train_cnn.py)
"""
import io

import joblib
import numpy as np
import pandas as pd
from fastapi import FastAPI, File, Form, HTTPException, UploadFile
from PIL import Image

from fusion import CLASSES, build_response

app = FastAPI(title='DermaScan AI')

# ---- model data klinis (LightGBM) ----
bundle = joblib.load('model_lightgbm.joblib')
assert list(bundle['encoder'].classes_) == CLASSES, 'urutan kelas LightGBM tidak sama'

# ---- model foto (CNN MobileNetV2) ----
cnn = None
preprocess = None
try:
    import tensorflow as tf
    cnn = tf.keras.models.load_model('cnn_mobilenetv2.keras')
    preprocess = tf.keras.applications.mobilenet_v2.preprocess_input
except Exception as e:  # server tetap jalan walau model CNN belum ada
    print('Model CNN tidak dimuat:', e)

SEX = {'male', 'female', 'unknown'}


def proba_tabular(age: int, sex: str, localization: str):
    d = pd.DataFrame([{'age': age, 'sex': sex, 'localization': localization}])
    d = pd.get_dummies(d)
    d = d.reindex(columns=bundle['columns'], fill_value=0).astype(float)
    return bundle['model'].predict_proba(d)[0]


def proba_cnn(data: bytes):
    img = Image.open(io.BytesIO(data)).convert('RGB').resize((224, 224))
    arr = preprocess(np.asarray(img, dtype='float32'))
    return cnn.predict(arr[None, ...], verbose=0)[0]


@app.get('/')
def root():
    return {'app': 'DermaScan AI', 'cnn_aktif': cnn is not None}


@app.post('/predict')
async def predict(
    age: int = Form(...),
    sex: str = Form(...),
    localization: str = Form(...),
    file: UploadFile = File(None),
):
    if not 0 <= age <= 120:
        raise HTTPException(status_code=422, detail='age harus 0 sampai 120')
    if sex not in SEX:
        raise HTTPException(status_code=422, detail='sex tidak valid')

    p_tab = proba_tabular(age, sex, localization)

    p_img = None
    if file is not None and cnn is not None:
        try:
            p_img = proba_cnn(await file.read())
        except Exception:
            raise HTTPException(status_code=422, detail='file gambar tidak valid')

    return build_response(p_tab, p_img)
