#!/usr/bin/env python3
"""SenseVoice Small 中文语音识别脚本（sherpa-onnx）。
用法: python3 speech_recognize.py <audio.wav>"""

import json
import re
import subprocess
import sys
import os

MODEL_PATH = "/opt/xiaohua/sensevoice/model.int8.onnx"
TOKENS_PATH = "/opt/xiaohua/sensevoice/tokens.txt"

try:
    import sherpa_onnx
    import soundfile as sf
except ImportError as e:
    print(json.dumps({"success": False, "error": f"依赖未安装: {e}"}))
    sys.exit(1)


def convert_to_wav(input_path, output_path):
    """用 ffmpeg 转换为 16kHz mono WAV"""
    subprocess.run(
        [
            "ffmpeg", "-y", "-i", input_path,
            "-ar", "16000", "-ac", "1", "-f", "wav",
            output_path
        ],
        capture_output=True,
        timeout=30,
    )
    return output_path


_recognizer = None


def get_recognizer():
    global _recognizer
    if _recognizer is None:
        if not os.path.exists(MODEL_PATH):
            raise FileNotFoundError(f"模型未安装: {MODEL_PATH}")
        _recognizer = sherpa_onnx.OfflineRecognizer.from_sense_voice(
            model=MODEL_PATH,
            tokens=TOKENS_PATH,
            use_itn=True,
            debug=False,
        )
    return _recognizer


def recognize(file_path):
    if not os.path.exists(MODEL_PATH):
        return {"success": False, "error": "模型未安装"}

    # 转换为标准格式
    wav_path = file_path
    if not file_path.lower().endswith('.wav'):
        wav_path = file_path + "_converted.wav"
        convert_to_wav(file_path, wav_path)

    try:
        audio, sample_rate = sf.read(wav_path, dtype="float32", always_2d=True)
        audio = audio[:, 0]  # 只取第一声道

        rec = get_recognizer()
        stream = rec.create_stream()
        stream.accept_waveform(sample_rate, audio)
        rec.decode_stream(stream)

        text = stream.result.text.strip()
    except Exception as e:
        return {"success": False, "error": str(e)}
    finally:
        # 清理临时文件
        if wav_path != file_path and os.path.exists(wav_path):
            os.unlink(wav_path)

    return {"success": True, "text": text}


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(json.dumps({"success": False, "error": "缺少音频文件路径"}))
        sys.exit(1)

    result = recognize(sys.argv[1])
    print(json.dumps(result, ensure_ascii=False))
