//
//  AudioPlayerManager.swift
//  green05
//
//  Created by Karina Kazbekova on 06.04.2026.
//

import SwiftUI
import AVFoundation

class AudioPlayerManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var isPlaying = false
    private var player: AVAudioPlayer?
    private var stopTimer: Timer?
    
    func playPreview(soundName: String, autoStopAfter duration: TimeInterval = 15.0) {
        stopTimer?.invalidate(); stop()
        let name = soundName.replacingOccurrences(of: ".mp3", with: "").replacingOccurrences(of: ".caf", with: "")
        guard let url = Bundle.main.url(forResource: name, withExtension: "caf") ?? Bundle.main.url(forResource: name, withExtension: "mp3") else {
            print("File not found: \(name)"); return
        }
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.delegate = self; player?.prepareToPlay(); player?.play(); isPlaying = true
            stopTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in self?.stop() }
        } catch { print("Audio error: \(error)") }
    }
    
    func stop() { stopTimer?.invalidate(); stopTimer = nil; player?.stop(); isPlaying = false }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) { stop() }
    deinit { stopTimer?.invalidate() }
}
