import json
import os
import time
import numpy as np
import tensorflow as tf
from PIL import Image

IMG_SIZE = (224, 224)
TEST_DIR = "../dataset/test_real_world"
CLASS_INDICES_PATH = "../models/class_indices.json"
OLD_FP16 = "../../flutter_app/assets/model/signalink_model_fp16.tflite"
OLD_INT8 = "../../flutter_app/assets/model/signalink_model_int8.tflite"
NEW_FP16 = "../tflite/signalink_model_fp16.tflite"
NEW_INT8 = "../tflite/signalink_model_int8.tflite"

with open(CLASS_INDICES_PATH) as f:
    class_indices = json.load(f)
idx_to_class = {v: k for k, v in class_indices.items()}


def load_image(path):
    img = Image.open(path).convert("RGB").resize(IMG_SIZE)
    return np.array(img, dtype=np.float32) / 255.0


def benchmark(tflite_path, is_int8):
    interpreter = tf.lite.Interpreter(model_path=tflite_path)
    interpreter.allocate_tensors()
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    correct = 0
    total = 0
    latencies = []

    for class_name in sorted(os.listdir(TEST_DIR)):
        class_dir = os.path.join(TEST_DIR, class_name)
        if not os.path.isdir(class_dir):
            continue
        for fname in os.listdir(class_dir):
            img = load_image(os.path.join(class_dir, fname))
            input_data = np.expand_dims(img, axis=0)

            if is_int8:
                input_data = (input_data * 255).astype(np.uint8)

            interpreter.set_tensor(input_details[0]["index"], input_data)
            start = time.perf_counter()
            interpreter.invoke()
            latencies.append((time.perf_counter() - start) * 1000)

            output = interpreter.get_tensor(output_details[0]["index"])
            predicted_idx = np.argmax(output)
            predicted_label = idx_to_class[predicted_idx]
            if predicted_label.upper() == class_name.upper():
                correct += 1
            total += 1

    return {
        "accuracy": correct / total if total else 0,
        "avg_latency_ms": np.mean(latencies) if latencies else 0,
        "p95_latency_ms": np.percentile(latencies, 95) if latencies else 0,
        "size_kb": os.path.getsize(tflite_path) / 1024,
        "n_samples": total,
    }


if __name__ == "__main__":
    models = [
        ("OLD FP16", OLD_FP16, False),
        ("OLD INT8", OLD_INT8, True),
        ("NEW FP16", NEW_FP16, False),
        ("NEW INT8", NEW_INT8, True),
    ]

    for label, path, is_int8 in models:
        print(f"Benchmarking {label}...")
        results = benchmark(path, is_int8)
        print(
            f"{label}: accuracy={results['accuracy']:.4f}, avg_ms={results['avg_latency_ms']:.2f}, "
            f"p95_ms={results['p95_latency_ms']:.2f}, size_kb={results['size_kb']:.0f}, n={results['n_samples']}"
        )
        print()
