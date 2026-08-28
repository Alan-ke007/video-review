import AVFoundation
import AppKit

let input = URL(fileURLWithPath: "/Users/a./Library/Containers/com.tencent.xinWeChat/Data/Documents/xwechat_files/wxid_199g12dhtfug22_9ebb/msg/video/2026-07/2d6546b49c0d93b54f564afb3edb6875.mp4")
let outputDir = URL(fileURLWithPath: "/Users/a./Documents/workspace/video_review/frames", isDirectory: true)
try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

let asset = AVURLAsset(url: input)
let durationSeconds = CMTimeGetSeconds(asset.duration)
let generator = AVAssetImageGenerator(asset: asset)
generator.appliesPreferredTrackTransform = true
generator.requestedTimeToleranceBefore = CMTime(seconds: 0.2, preferredTimescale: 600)
generator.requestedTimeToleranceAfter = CMTime(seconds: 0.2, preferredTimescale: 600)

let sampleCount = 12
let times = (0..<sampleCount).map { index -> CMTime in
    let t = max(0.0, min(durationSeconds - 0.1, durationSeconds * Double(index + 1) / Double(sampleCount + 1)))
    return CMTime(seconds: t, preferredTimescale: 600)
}

for (index, time) in times.enumerated() {
    let image = try generator.copyCGImage(at: time, actualTime: nil)
    let bitmap = NSBitmapImageRep(cgImage: image)
    guard let data = bitmap.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "ExtractFrames", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not encode PNG"])
    }
    let out = outputDir.appendingPathComponent(String(format: "frame_%02d_%.1fs.png", index + 1, CMTimeGetSeconds(time)))
    try data.write(to: out)
    print(out.path)
}

print("duration=\(durationSeconds)")
