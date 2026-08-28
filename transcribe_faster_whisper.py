from pathlib import Path

from faster_whisper import WhisperModel


audio = Path("/Users/a./Documents/workspace/video_review/audio/source_audio.m4a")
out = Path("/Users/a./Documents/workspace/video_review/audio/transcript_faster_whisper.txt")

model = WhisperModel("small", device="cpu", compute_type="int8")
segments, info = model.transcribe(
    str(audio),
    language="zh",
    beam_size=5,
    vad_filter=True,
    vad_parameters={"min_silence_duration_ms": 500},
)

lines = [
    f"language={info.language} probability={info.language_probability:.3f}",
    "",
]

for seg in segments:
    start = f"{int(seg.start // 60):02d}:{seg.start % 60:05.2f}"
    end = f"{int(seg.end // 60):02d}:{seg.end % 60:05.2f}"
    lines.append(f"[{start} -> {end}] {seg.text.strip()}")

out.write_text("\n".join(lines) + "\n", encoding="utf-8")
print(out)
