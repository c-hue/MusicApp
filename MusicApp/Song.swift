import SwiftUI
import Foundation

struct Song: Identifiable, Codable, Equatable {
    let id: UUID // unique identifier for each song
    let title: String // title name
    let artist: String // artist name
    let urlString: String // URL string where song file is located
    
    init(title: String, artist: String, urlString: String) {
        self.id = UUID()
        self.title = title
        self.artist = artist
        self.urlString = urlString
    }
}
