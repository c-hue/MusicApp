import SwiftUI
import Foundation
import Combine

// loads and saves songs to local storage
class SongLoader: ObservableObject {
    @Published var songs: [Song] = [] // array of songs
    private let songsKey = "savedSongs" // key to store songs in UserDefaults
    
    // initialize and load existing songs from storage
    init() {
        loadSongs()
    }
    
    // loads songs from storage
    func loadSongs() {
        if let data = UserDefaults.standard.data(forKey: songsKey) {
            if let decoded = try? JSONDecoder().decode([Song].self, from : data) {
                songs = decoded
            }
        }
    }
    
    // save current songs array to UserDefaults
    func saveSongs() {
        if let encoded = try? JSONEncoder().encode(songs) {
            UserDefaults.standard.set(encoded, forKey: songsKey)
        }
    }
    
    // add new song
    func addSong(title: String, artist: String, urlString: String) {
        // clean user input
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let artist = artist.trimmingCharacters(in: .whitespacesAndNewlines)
        let urlString = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
            
        let newSong = Song(title: title, artist: artist, urlString: urlString)
        songs.append(newSong)
        saveSongs()
    }
    
    // delete song from library
    func deleteSong(at offsets: IndexSet) {
        songs.remove(atOffsets: offsets)
        saveSongs()
    }
}
