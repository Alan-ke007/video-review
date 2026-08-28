import Foundation
import Speech

let audioURL = URL(fileURLWithPath: "/Users/a./Documents/workspace/video_review/audio/source_audio.m4a")
let outputURL = URL(fileURLWithPath: "/Users/a./Documents/workspace/video_review/audio/transcript.txt")
let locale = Locale(identifier: "zh_CN")

func requestAuthorization() async -> SFSpeechRecognizerAuthorizationStatus {
    await withCheckedContinuation { continuation in
        SFSpeechRecognizer.requestAuthorization { status in
            continuation.resume(returning: status)
        }
    }
}

func recognize(url: URL) async throws -> String {
    guard let recognizer = SFSpeechRecognizer(locale: locale) else {
        throw NSError(domain: "Transcribe", code: 1, userInfo: [NSLocalizedDescriptionKey: "Chinese speech recognizer unavailable"])
    }
    let request = SFSpeechURLRecognitionRequest(url: url)
    request.shouldReportPartialResults = false
    request.requiresOnDeviceRecognition = false

    return try await withCheckedThrowingContinuation { continuation in
        var didResume = false
        let task = recognizer.recognitionTask(with: request) { result, error in
            if let error, !didResume {
                didResume = true
                continuation.resume(throwing: error)
                return
            }
            if let result, result.isFinal, !didResume {
                didResume = true
                continuation.resume(returning: result.bestTranscription.formattedString)
            }
        }
        DispatchQueue.global().asyncAfter(deadline: .now() + 900) {
            if !didResume {
                didResume = true
                task.cancel()
                continuation.resume(throwing: NSError(domain: "Transcribe", code: 2, userInfo: [NSLocalizedDescriptionKey: "Recognition timed out"]))
            }
        }
    }
}

let status = await requestAuthorization()
guard status == .authorized else {
    fputs("Speech recognition not authorized: \(status.rawValue)\n", stderr)
    exit(2)
}

do {
    let text = try await recognize(url: audioURL)
    try text.write(to: outputURL, atomically: true, encoding: .utf8)
    print(outputURL.path)
} catch {
    fputs("Transcription failed: \(error)\n", stderr)
    exit(1)
}
