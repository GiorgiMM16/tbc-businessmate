import Foundation
import Speech
import AVFoundation
internal import Combine

@MainActor
final class VoicePopupViewModel: ObservableObject {
    @Published var transcript: String = ""
    @Published var statusText: String = "მოსმენა..."
    @Published var isListening: Bool = false
    
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var silenceTimer: Timer?
    private var lastSpeechDate = Date()
    
    // ✅ no longer private so the view can supply it safely
    private let onSend: (String) -> Void
    let onDismiss: () -> Void
    
    init(onSend: @escaping (String) -> Void, onDismiss: @escaping () -> Void) {
        self.onSend = onSend
        self.onDismiss = onDismiss
    }
    
    func start() {
        requestAuthorizationIfNeeded()
    }
    
    func stopAndSend() {
        stopRecording()
        let text = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.isEmpty {
            onSend(text)
        }
        onDismiss()
    }
    
    func cancel() {
        stopRecording()
        onDismiss()
    }
    
    private func requestAuthorizationIfNeeded() {
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            Task { @MainActor in
                guard let self else { return }
                switch status {
                case .authorized:
                    self.startRecording()
                default:
                    self.statusText = "წვდომა არ არის"
                }
            }
        }
    }
    
    private func startRecording() {
        if audioEngine.isRunning { return }
        isListening = true
        transcript = ""
        statusText = "მოსმენა..."
        lastSpeechDate = Date()
        
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.record, mode: .measurement, options: .duckOthers)
        try? session.setActive(true, options: .notifyOthersOnDeactivation)
        
        request = SFSpeechAudioBufferRecognitionRequest()
        request?.shouldReportPartialResults = true
        
        let input = audioEngine.inputNode
        let format = input.outputFormat(forBus: 0)
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.request?.append(buffer)
        }
        
        audioEngine.prepare()
        try? audioEngine.start()
        
        task = recognizer?.recognitionTask(with: request!, resultHandler: { [weak self] result, error in
            guard let self else { return }
            
            if let result = result {
                let newText = result.bestTranscription.formattedString
                if newText != self.transcript {
                    self.transcript = newText
                    self.lastSpeechDate = Date()
                }
            }
            
            if error != nil {
                self.stopRecording()
            }
        })
        
        startSilenceTimer()
    }
    
    private func stopRecording() {
        isListening = false
        silenceTimer?.invalidate()
        silenceTimer = nil
        
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        
        request = nil
        task = nil
    }
    
    private func startSilenceTimer() {
        silenceTimer?.invalidate()
        silenceTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            guard let self else { return }
            guard self.isListening else { return }
            
            if Date().timeIntervalSince(self.lastSpeechDate) > 3.5 {
                self.stopAndSend()
            }
        }
    }
}
