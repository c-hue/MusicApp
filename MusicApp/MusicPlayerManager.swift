import SwiftUI
import AVFoundation
import Combine
import Foundation

// manages audio playback functionality
class MusicPlayerManager: ObservableObject {
    private var player: AVPlayer? // audio player instance
    private var timeObserver: Any? // timer to update playback progress

    var songs: [Song] = [] // list of songs
    @Published var isPlaying = false // if song is currently playing
    @Published var currentSong: Song? // song currently playing
    
    @Published var currentTime: Double = 0.0 // current playback time (s)
    @Published var duration: Double = 0.0 // total duration of song (s)
    
    // play specific song
    func play(_ song: Song) {
        stop() // stop currently playing song
        guard let url = URL(string: song.urlString) else {return}
        
        let playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)
        
        currentSong = song
        player?.play()
        isPlaying = true
        
        // Add observer to track playback progress
        addTimeObserver()
        NotificationCenter.default.addObserver(self, selector: #selector(songDidFinish), name: .AVPlayerItemDidPlayToEndTime, object: playerItem)
    }
    
    // pause song
    func pause() {
        player?.pause()
        isPlaying = false
    }
    
    // resume playing paused song
    func resume() {
        player?.play()
        isPlaying = true
    }
    
    // stop song completely
    func stop() {
        player?.pause()
        
        // Remove time observer
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
            timeObserver = nil
        }
        
        // Reset player and state
        player = nil
        isPlaying = false
        currentSong = nil
        currentTime = 0
        duration = 0
    }
        
    // play next song in list
    func next() {
        guard let current = currentSong else {return}
        
        if let currentIndex = songs.firstIndex(where: {$0.id == current.id}) {
            let nextIndex = (currentIndex + 1) % songs.count
            if nextIndex < songs.count {
                play(songs[nextIndex])
            }
        }
    }
    
    // play previous song in list
    func previous() {
        guard let current = currentSong else {return}
        if let currentIndex = songs.firstIndex(where: {$0.id == current.id}) {
            let prevIndex = currentIndex == 0 ? songs.count - 1 : currentIndex - 1
            if prevIndex >= 0 && prevIndex < songs.count {
                play(songs[prevIndex])
            }
        }
    }
    
    // go to specific time in the song
    func seek(to time: Double) {
        let cmTime = CMTime(seconds: time, preferredTimescale: 1)
        player?.seek(to: cmTime)
    }
    
    // add time observer
    private func addTimeObserver() {
        // Create inteval for updates every 0.5 seconds
        let interval = CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        
        // add periodic time observer
        timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue:.main) {[weak self] time in
            self?.currentTime = time.seconds // update current time
            if let duration = self?.player?.currentItem?.duration.seconds, !duration.isNaN {
                self?.duration = duration // update duration
            }
        }
    }
    
    // stops player when song is finished playing
    @objc private func songDidFinish() {
        stop()
    }
}
