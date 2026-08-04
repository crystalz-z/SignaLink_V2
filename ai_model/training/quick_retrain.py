import json
import os

import tensorflow as tf
from tensorflow.keras import layers, models
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras.applications.mobilenet_v2 import preprocess_input
from tensorflow.keras.preprocessing.image import ImageDataGenerator

IMG_SIZE = (224, 224)
BATCH_SIZE = 32
TRAIN_DIR = "../dataset/train"
MODEL_OUT_DIR = "../models"
NUM_CLASSES = 29
STEPS_PER_EPOCH = 120
VALIDATION_STEPS = 30
MAX_EPOCHS = 8

os.makedirs(MODEL_OUT_DIR, exist_ok=True)

train_datagen = ImageDataGenerator(
    preprocessing_function=preprocess_input,
    validation_split=0.2,
    rotation_range=15,
    zoom_range=0.15,
    width_shift_range=0.1,
    height_shift_range=0.1,
    brightness_range=(0.7, 1.3),
    horizontal_flip=False,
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

base_model = MobileNetV2(input_shape=(*IMG_SIZE, 3), include_top=False, weights="imagenet")
base_model.trainable = False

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

early_stop = tf.keras.callbacks.EarlyStopping(
    monitor="val_accuracy",
    patience=2,
    restore_best_weights=True,
)

print("=== Quick head-only retrain (preprocess_input fix) ===")
history = model.fit(
    train_gen,
    validation_data=val_gen,
    epochs=MAX_EPOCHS,
    steps_per_epoch=STEPS_PER_EPOCH,
    validation_steps=VALIDATION_STEPS,
    callbacks=[early_stop],
)

best_val_acc = max(history.history["val_accuracy"])
print(f"\nFINAL best val_accuracy: {best_val_acc:.4f}")
model.save(os.path.join(MODEL_OUT_DIR, "signalink_asl_model.keras"))
print(f"Saved model to {MODEL_OUT_DIR}/signalink_asl_model.keras")
with open(os.path.join(MODEL_OUT_DIR, "class_indices.json"), "w") as f:
    json.dump(train_gen.class_indices, f, indent=2)
print("Saved class_indices.json")
