"""
benchmark_tflite.py — Produces the empirical accuracy + latency numbers
your dissertation evaluation chapter needs. Run this against the held-out
test_real_world/ set (never used in training) for an honest generalization
accuracy claim, not just validation accuracy from the same clean distribution.
"""

import tensorflow as tf
import numpy as np
import time
import os
import json
from PIL import Image

TFLITE_DIR = "../tflite"
TEST_DIR = "../dataset/test_real_world"  # Dan Rasband's noisy-background test set
CLASS_INDICES_PATH = "../models/class_indices.json"
IMG_SIZE = (224, 224)
N_LATENCY_RUNS = 50  # run inference this many times to get a stable average

with open(CLASS_INDICES_PATH) as f:
    class_indices = json.load(f)
idx_to_class = {v: k for k, v in class_indices.items()}


def load_image(path):
    img = Image.open(path).convert("RGB").resize(IMG_SIZE)
    return np.array(img, dtype=np.float32) / 255.0


def benchmark_model(tflite_path, is_int8):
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
            latencies.append((time.perf_counter() - start) * 1000)  # ms

            output = interpreter.get_tensor(output_details[0]["index"])
            predicted_idx = np.argmax(output)
            predicted_label = idx_to_class[predicted_idx]

            if predicted_label.upper() == class_name.upper():
                correct += 1
            total += 1

    accuracy = correct / total if total else 0
    avg_latency = np.mean(latencies)
    p95_latency = np.percentile(latencies, 95)
    size_kb = os.path.getsize(tflite_path) / 1024

    return {
        "accuracy": accuracy,
        "avg_latency_ms": avg_latency,
        "p95_latency_ms": p95_latency,
        "model_size_kb": size_kb,
        "n_samples": total,
    }


if __name__ == "__main__":
    print("Benchmarking FP16 model...")
    fp16_results = benchmark_model(
        os.path.join(TFLITE_DIR, "signalink_model_fp16.tflite"), is_int8=False
    )

    print("Benchmarking INT8 model...")
    int8_results = benchmark_model(
        os.path.join(TFLITE_DIR, "signalink_model_int8.tflite"), is_int8=True
    )

    print("\n=== RESULTS (put this table directly in your dissertation) ===")
    print(f"{'Metric':<20}{'FP16':<15}{'INT8':<15}")
    print(f"{'Accuracy':<20}{fp16_results['accuracy']:.1%}{'':<7}{int8_results['accuracy']:.1%}")
    print(f"{'Avg Latency (ms)':<20}{fp16_results['avg_latency_ms']:.1f}{'':<10}{int8_results['avg_latency_ms']:.1f}")
    print(f"{'P95 Latency (ms)':<20}{fp16_results['p95_latency_ms']:.1f}{'':<10}{int8_results['p95_latency_ms']:.1f}")
    print(f"{'Model Size (KB)':<20}{fp16_results['model_size_kb']:.0f}{'':<10}{int8_results['model_size_kb']:.0f}")
    print(f"{'Test samples':<20}{fp16_results['n_samples']}")

    with open("../models/benchmark_results.json", "w") as f:
        json.dump({"fp16": fp16_results, "int8": int8_results}, f, indent=2)
    print("\nSaved raw results to ai_model/models/benchmark_results.json")
