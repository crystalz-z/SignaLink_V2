"""
train_model.py — SignaLink ASL alphabet classifier
Transfer learning on MobileNetV2, matching the README's stated tech stack.

Expected folder layout (matches ARCHITECTURE.md):
  ai_model/
    dataset/
      train/           <- Kaggle "ASL Alphabet" (grassknoted), one folder per class
      test_real_world/ <- Kaggle "ASL Alphabet Test" (Dan Rasband), held-out, NEVER trained on
    training/
      train_model.py   <- this file
    models/             <- output .h5/.keras saved here

Download (requires `pip install kaggle` + your kaggle.json API key configured):
  kaggle datasets download -d grassknoted/asl-alphabet -p ai_model/dataset --unzip
  kaggle datasets download -d danrasband/asl-alphabet-test -p ai_model/dataset --unzip
"""

import tensorflow as tf
from tensorflow.keras import layers, models
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras.preprocessing.image import ImageDataGenerator
import os

# ---- Config ----
IMG_SIZE = (224, 224)          # MobileNetV2's native input size
BATCH_SIZE = 32
EPOCHS_HEAD = 10                # training just the new classification head
EPOCHS_FINE_TUNE = 8            # unfreezing top layers for fine-tuning
TRAIN_DIR = "../dataset/train"
MODEL_OUT_DIR = "../models"
NUM_CLASSES = 29  # A-Z + space/nothing/delete; drop to 24 if excluding J/Z (motion letters)

os.makedirs(MODEL_OUT_DIR, exist_ok=True)

# ---- Data pipeline with augmentation ----
# Augmentation matters here specifically: the training set is studio-clean,
# but your held-out test set (and real demo conditions) are noisy — so
# augmenting for lighting/rotation/zoom narrows that gap. Cite this choice
# in your dissertation as a direct response to the generalization problem.
train_datagen = ImageDataGenerator(
    rescale=1.0 / 255,
    validation_split=0.2,
    rotation_range=15,
    zoom_range=0.15,
    width_shift_range=0.1,
    height_shift_range=0.1,
    brightness_range=(0.7, 1.3),  # helps with skin-tone / lighting variation
    horizontal_flip=False,        # NOTE: do NOT flip ASL images — handedness matters
)

train_gen = train_datagen.flow_from_directory(
    TRAIN_DIR,
    target_size=IMG_SIZE,
    batch_size=BATCH_SIZE,
    class_mode="categorical",
    subset="training",
)

val_gen = train_datagen.flow_from_directory(
    TRAIN_DIR,
    target_size=IMG_SIZE,
    batch_size=BATCH_SIZE,
    class_mode="categorical",
    subset="validation",
)

# ---- Build model: MobileNetV2 base + custom head ----
base_model = MobileNetV2(
    input_shape=(*IMG_SIZE, 3),
    include_top=False,
    weights="imagenet",
)
base_model.trainable = False  # freeze for stage 1

model = models.Sequential([
    base_model,
    layers.GlobalAveragePooling2D(),
    layers.Dropout(0.3),
    layers.Dense(128, activation="relu"),
    layers.Dropout(0.2),
    layers.Dense(NUM_CLASSES, activation="softmax"),
])

model.compile(
    optimizer=tf.keras.optimizers.Adam(learning_rate=1e-3),
    loss="categorical_crossentropy",
    metrics=["accuracy"],
)

print("=== Stage 1: training classification head (base frozen) ===")
history_head = model.fit(
    train_gen,
    validation_data=val_gen,
    epochs=EPOCHS_HEAD,
)

# ---- Stage 2: fine-tune top layers of MobileNetV2 ----
# This is the "research-led development" your marking guide wants documented:
# freeze->finetune is a standard transfer-learning practice, cite it as such.
base_model.trainable = True
FINE_TUNE_AT = len(base_model.layers) - 30  # unfreeze only the last ~30 layers
for layer in base_model.layers[:FINE_TUNE_AT]:
    layer.trainable = False

model.compile(
    optimizer=tf.keras.optimizers.Adam(learning_rate=1e-5),  # much smaller LR for fine-tuning
    loss="categorical_crossentropy",
    metrics=["accuracy"],
)

print("=== Stage 2: fine-tuning top layers ===")
history_finetune = model.fit(
    train_gen,
    validation_data=val_gen,
    epochs=EPOCHS_FINE_TUNE,
)

# ---- Save ----
model.save(os.path.join(MODEL_OUT_DIR, "signalink_asl_model.keras"))
print(f"Saved model to {MODEL_OUT_DIR}/signalink_asl_model.keras")

# Save class index mapping — you'll need this in Flutter to map model
# output index -> letter. Keep this file, it's required by tflite_service.dart later.
import json
with open(os.path.join(MODEL_OUT_DIR, "class_indices.json"), "w") as f:
    json.dump(train_gen.class_indices, f, indent=2)
print("Saved class_indices.json — copy this into flutter_app/assets/ later")
