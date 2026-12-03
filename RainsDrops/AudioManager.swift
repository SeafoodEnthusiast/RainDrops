//
//  AudioManager.swift
//  RainDrops
//
//  Created by Alessandro Moreno Lawadinata on 25/03/26.
//

import AVFoundation
import AudioToolbox
import Combine

class AudioManager: ObservableObject {
    private var rainPlayer: AVAudioPlayer?
    private var fanfarePlayer: AVAudioPlayer?
    private var wipePlayer: AVAudioPlayer?
    private var fanfareTimer: Timer?

    init() {
        setupRain()
        setupFanfare()
        setupWipe()
    }


    private func setupRain() {
        guard let url = Bundle.main.url(
            forResource: "do_what_you_want-light-rain-sound-of-rain-328524",
            withExtension: "mp3"
        ) else {
            print("File hujan not found")
            return
        }
        rainPlayer = try? AVAudioPlayer(contentsOf: url)
        rainPlayer?.numberOfLoops = -1
        rainPlayer?.volume = 0.4
        rainPlayer?.prepareToPlay()
    }

    private func setupFanfare() {
        guard let url = Bundle.main.url(
            forResource: "audiopapkin-forest-atmosphere-007localization-poland-330007",
            withExtension: "mp3"
        ) else {
            print("File fanfare not found")
            return
        }
        fanfarePlayer = try? AVAudioPlayer(contentsOf: url)
        fanfarePlayer?.volume = 0.4
        fanfarePlayer?.prepareToPlay()
    }

    private func setupWipe() {
        guard let url = Bundle.main.url(
            forResource: "freesound_community-window-wipe-106600",
            withExtension: "mp3"
        ) else {
            print("File wipe not found")
            return
        }
        wipePlayer = try? AVAudioPlayer(contentsOf: url)
        wipePlayer?.volume = 0.8
        wipePlayer?.prepareToPlay()
    }

    

    func startRain() {
        rainPlayer?.currentTime = 0
        rainPlayer?.play()
    }

    func stopRain() {
        rainPlayer?.setVolume(0, fadeDuration: 1.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.rainPlayer?.stop()
            self.rainPlayer?.volume = 0.6
        }
    }

    func playWipeSound() {
        if let player = wipePlayer {
                if !player.isPlaying || player.currentTime > 0.4 {
                    player.currentTime = 0
                    player.play()
                }
            } else {
                AudioServicesPlaySystemSound(1104)
            }
    }

    func playFanfare(maxDuration: Double = 3.0) {
            fanfarePlayer?.currentTime = 0
            fanfarePlayer?.play()

            fanfareTimer?.invalidate()
            fanfareTimer = Timer.scheduledTimer(withTimeInterval: maxDuration, repeats: false) { _ in
                self.fanfarePlayer?.setVolume(0, fadeDuration: 1.0)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.fanfarePlayer?.stop()
                    self.fanfarePlayer?.volume = 0.4
                }
            }
        }

    func stopAll() {
        rainPlayer?.stop()
        wipePlayer?.stop()
        fanfarePlayer?.stop()
    }
}
