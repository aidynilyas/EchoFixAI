# EchoFix (SwiftUI MVP)

EchoFix is a fully on-device MVP that records a mechanical sound, computes a log-mel embedding, and runs a nearest-neighbor similarity search against a bundled reference library. No server-side compute. No raw waveform matching.

## Run
1. Open `EchoFix.xcodeproj` in Xcode (Swift 5.9+).
2. Select a simulator or device and build/run.
3. Tap **Record Sound** and capture 10–15 seconds of audio.

## How the pipeline works
Record → Quality Check → Preprocess → Log-mel spectrogram → Embedding → Cosine similarity search → Confidence + guidance

All DSP and ML runs on-device using AVFoundation, Accelerate/vDSP, and Core ML.

## Reference embeddings
The app loads a bundled JSON library:
- Path: `EchoFix/Resources/ReferenceEmbeddings.json`
- Format:
  ```json
  {
    "version": 1,
    "dimension": 128,
    "items": [
      { "id": "ref_001", "label": "Wheel bearing hum", "context": "...", "embedding": [0.01, ...] }
    ]
  }
  ```

To add real reference sounds later:
1. Generate embeddings from real recordings using the same preprocessing settings.
2. Add new items to `ReferenceEmbeddings.json` (same dimension).
3. Keep embeddings normalized to unit length.

## Swap in a real Core ML embedding model
The pipeline defaults to the toy embedding model so the MVP runs without a model file.

To use a real Core ML model:
1. Add a compiled model to the bundle: `EchoFixEmbedding.mlmodelc`.
2. Set `AppConfig.useCoreML = true` in `EchoFix/App/AppConfig.swift`.
3. Ensure your model expects input named `log_mel` (shape: `[frames, melBands]`) and outputs `embedding`.

Only `EchoFix/ML/CoreMLEmbeddingModel.swift` needs updates if your model uses different input/output names.

## Data storage
Scan history is stored as JSON in the app’s documents directory:
- File: `scans.json`
- Each entry includes timestamp, audio file path, top matches, confidence, and QC notes.

## Disclaimer
Informational only; consult a professional.
