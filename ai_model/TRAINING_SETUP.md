# SignaLink — AI Model Training Setup

## 1. Install Python dependencies

```bash
pip install tensorflow kaggle pillow numpy skin-tone-classifier
```

## 2. Get a Kaggle API key

1. Go to kaggle.com → Account → "Create New API Token" → downloads `kaggle.json`
2. Place it at `~/.kaggle/kaggle.json` (Mac/Linux) or `C:\Users\<you>\.kaggle\kaggle.json` (Windows)

## 3. Download both datasets into the right folders

```bash
cd ai_model
mkdir -p dataset/train dataset/test_real_world

# Main training set (87,000 images, studio-clean)
kaggle datasets download -d grassknoted/asl-alphabet -p dataset/train --unzip

# Held-out real-world test set (noisy backgrounds) — DO NOT train on this
kaggle datasets download -d danrasband/asl-alphabet-test -p dataset/test_real_world --unzip
```

After unzipping, double check the folder structure looks like:
```
dataset/
├── train/
│   ├── A/  (thousands of images)
│   ├── B/
│   └── ... (one folder per letter/class)
└── test_real_world/
    ├── A/  (a few dozen images)
    ├── B/
    └── ...
```
If Kaggle nests things one level deeper (e.g. `train/asl_alphabet_train/A/`), move the class folders up one level so the scripts below find them directly.

## 4. Run the pipeline, in this order

```bash
cd training

# Stage 1: train the model (this will take a while — hours on CPU,
# much faster if you have a GPU or use Google Colab instead)
python train_model.py

# Stage 2: convert to both FP16 and INT8 TFLite
python convert_to_tflite.py

# Stage 3: benchmark both against the held-out real-world test set
python benchmark_tflite.py

# Stage 4 (do this whenever, doesn't depend on the model): dataset audit
python dataset_audit.py
```

**If you don't have a GPU:** training MobileNetV2 transfer learning on CPU for the full 87k-image dataset will be slow. Given your deadline, consider running `train_model.py` in **Google Colab** instead (free GPU) — just upload the dataset there, or mount Google Drive. Same script works, just change the `TRAIN_DIR` path.

## 5. What goes in your dissertation from this

- **`benchmark_results.json`** → your FP16 vs INT8 accuracy/latency/size table (Evaluation chapter)
- **`skin_tone_audit_results.json`** → your Dataset Audit Module writeup (FR5), including the honest limitation that hand-gesture images mostly won't have detectable faces
- **The freeze→fine-tune training strategy** in `train_model.py` → cite as standard transfer learning practice (Yosinski et al., 2014 is the classic reference for this technique if you want a citation)

## 6. Citations to use (Harvard style, adjust to your reference manager)

- Rejón Pina, D. and Ma, C. (2023) *Automatic Facial Skin-Tone Classifier*. [skin-tone-classifier package]
- Sandler, M. et al. (2018) *MobileNetV2: Inverted Residuals and Linear Bottlenecks*. CVPR.
- Kaggle dataset: grassknoted, *ASL Alphabet* [dataset]. Kaggle.
- Kaggle dataset: Rasband, D., *ASL Alphabet Test* [dataset]. Kaggle.
