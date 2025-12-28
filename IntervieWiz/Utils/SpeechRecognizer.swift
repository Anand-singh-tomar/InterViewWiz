//
//  SpeechRecognizer.swift
//  IntervieWiz
//
//  Created by Anand Singh on 16/11/25.
//

import Foundation
import Speech
import AVFoundation
class SpeechRecognizer: NSObject, ObservableObject {
    
    @Published var transcribedText: String = ""
    @Published var isRecording = false
    
    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    
    override init() {
        super.init()
        requestPermissions()
    }
    
    func requestPermissions() {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            print("Microphone permission:", granted)
        }
        
        SFSpeechRecognizer.requestAuthorization { status in
            print("Speech permission:", status.rawValue)
        }
    }
    
    func startRecording() {
        
        // ❗ If running in Preview — NO microphone — prevent crash
//        #if targetEnvironment(simulator)
//        print("⚠️ Speech not supported in simulator — preventing crash.")
//        return
//        #endif
        stopRecording()
        
        // Configure audio session
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.record, mode: .measurement, options: .duckOthers)
        try? session.setActive(true, options: .notifyOthersOnDeactivation)
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        recognitionRequest?.shouldReportPartialResults = true
        
        let inputNode = audioEngine.inputNode
        
        let inputFormat = inputNode.outputFormat(forBus: 0)
        
        // ❗ Validate input format — prevents your crash
        guard inputFormat.sampleRate > 0, inputFormat.channelCount > 0 else {
            print("❌ Invalid microphone format — cannot start recording.")
            return
        }
        
        recognitionTask = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))?
            .recognitionTask(with: recognitionRequest!) { result, error in
                if let result = result {
                    DispatchQueue.main.async {
                        self.transcribedText = result.bestTranscription.formattedString
                    }
                }
            }
        
        // Install tap safely
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        do {
            try audioEngine.start()
        } catch {
            print("❌ Error starting audio engine:", error.localizedDescription)
            return
        }
        
        DispatchQueue.main.async {
            self.isRecording = true
        }
    }
    
    func stopRecording() {
        isRecording = false
        
        audioEngine.stop()
        
        if audioEngine.inputNode.numberOfInputs > 0 {
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
    }
}
