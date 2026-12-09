#!/usr/bin/env bash
set -euo pipefail
base='https://huggingface.co/rhasspy/piper-voices/resolve/v1.0.0/de/de_DE/thorsten/medium'
model=de_DE-thorsten-medium.onnx
for file in "$model" "$model.json";do curl --retry 4 -fsSL "$base/$file?download=true" -o "$file";done
sha256sum "$model" "$model.json"
echo "7e64762d8e5118bb578f2eea6207e1a35a8e0c30595010b666f983fc87bb7819  $model" | sha256sum -c -
python3 -m venv .radio
.radio/bin/pip install --quiet 'piper-tts==1.3.0' 'onnxruntime==1.22.1' 'numpy==2.2.5'
.radio/bin/python addons/podcast/render.py
ffmpeg -v error -i episode/key.mp3 -f null -
sha256sum episode/*
