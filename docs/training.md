# Training and model export

## What this folder does
This folder contains the Python workflow for training the ASL classifier, converting it to TensorFlow Lite, benchmarking the exported models, and auditing the dataset.

## Main files
- train_model.py: builds a MobileNetV2 transfer-learning model, saves a Keras checkpoint, and writes the class-index mapping used by Flutter.
- convert_to_tflite.py: exports both FP16 and INT8 TFLite models from the trained Keras model.
- benchmark_tflite.py: evaluates the exported models against the held-out real-world dataset and records latency and accuracy metrics.
- dataset_audit.py: audits the dataset for skin-tone diversity and writes a JSON summary.

## Key classes/functions
- The training script uses ImageDataGenerator and staged fine-tuning to train a MobileNetV2 head and then fine-tune the upper layers.
- The conversion script produces both FP16 and INT8 variants and uses a representative dataset for INT8 calibration.
- The benchmarking script compares model accuracy and latency to justify the deployment choice.

## Connections to other folders
The training pipeline produces the artifacts consumed by the Flutter app under flutter_app/assets/model and the services layer in flutter_app/lib/services.
