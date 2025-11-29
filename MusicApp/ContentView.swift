import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var songLoader = SongLoader() // instance of song loader
    @StateObject private var playerManager = MusicPlayerManager() // instance of music player manager
    
    @State private var addSongSheet = false // song sheet visibility
    
    // State variables for new song input fields
    @State private var newSongTitle = ""
    @State private var newSongArtist = ""
    @State private var newSongURL = ""
    
    //  function to format time in MM:SS
    private func formatTime(_ time: Double) -> String {
        guard !time.isNaN && !time.isInfinite else { return "0:00" }
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    // function to clear input fields
    private func clearFields() {
        newSongTitle = ""
        newSongArtist = ""
        newSongURL = ""
    }
    
    // song row view
    private func songRow(for song: Song) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(song.title)
                    .font(.headline)
                Text(song.artist)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            Spacer()
            
            if let currentSong = playerManager.currentSong, currentSong.id == song.id && playerManager.isPlaying {
                Image(systemName: "speaker.wave.2.fill")
                    .foregroundColor(.blue)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            playerManager.play(song)
        }
    }
    
    // playback controls
    private var playbackControls: some View {
        VStack(spacing: 10) {
            Divider()
            
            // song and artist title
            VStack {
                Text(playerManager.currentSong?.title ?? "")
                    .font(.headline)
                Text(playerManager.currentSong?.artist ?? "")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            HStack {
                Text(formatTime(playerManager.currentTime))
                    .font(.caption) // current play time
                
                // playback slider
                Slider(
                    value: Binding(
                        get: { playerManager.currentTime },
                        set: { playerManager.seek(to: $0) }
                    ),
                    in: 0...max(playerManager.duration, 1)
                )
                
                Text(formatTime(playerManager.duration))
                    .font(.caption) // total duration
            }
            .padding(.horizontal)
            
            HStack(spacing: 40) {
                // previous button
                Button(action: { playerManager.previous() }) {
                    Image(systemName: "backward.fill")
                        .font(.title2)
                        .foregroundColor(.primary)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(songLoader.songs.isEmpty)
                
                // stop button
                Button(action: { playerManager.stop() }) {
                    Image(systemName: "stop.fill")
                        .font(.title)
                        .foregroundColor(.primary)
                }
                .buttonStyle(PlainButtonStyle())
                
                // pause and resume button (toggles between)
                Button(action: {
                    if playerManager.isPlaying {
                        playerManager.pause()
                    } else if playerManager.currentSong != nil {
                        playerManager.resume()
                    }
                }) {
                    Image(systemName: playerManager.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title)
                        .foregroundColor(.primary)
                }
                .buttonStyle(PlainButtonStyle())
                
                // next button
                Button(action: { playerManager.next() }) {
                    Image(systemName: "forward.fill")
                        .font(.title2)
                        .foregroundColor(.primary)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(songLoader.songs.isEmpty)
            }
            .padding(.bottom)
        }
        .padding()
        .background(Color(.systemGray6))
    }
    
    // list of songs
    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                List {
                    ForEach(songLoader.songs) { song in
                        songRow(for: song)
                    }
                    .onDelete(perform: songLoader.deleteSong)
                    
                    if playerManager.currentSong != nil {
                        Color.clear
                            .frame(height: 180)
                            .listRowBackground(Color.clear)
                    }
                }
                .listStyle(PlainListStyle())
                .onChange(of: songLoader.songs) { oldValue, newValue in
                    playerManager.songs = newValue
                }
                .onAppear {
                    playerManager.songs = songLoader.songs
                }
                
                if playerManager.currentSong != nil {
                    playbackControls
                }
            }
            .navigationTitle("Music Library")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { addSongSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $addSongSheet) {
                addSongView
            }
        }
    }
    
    // add song sheet
    private var addSongView: some View {
        NavigationView {
            Form {
                TextField("Song Title", text: $newSongTitle)
                TextField("Artist", text: $newSongArtist)
                TextField("URL", text: $newSongURL)
                    .autocapitalization(.none)
            }
            .navigationTitle("Add Song")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        addSongSheet = false
                        clearFields()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        songLoader.addSong(
                            title: newSongTitle,
                            artist: newSongArtist,
                            urlString: newSongURL
                        )
                        addSongSheet = false
                        clearFields()
                    }
                    .disabled(newSongTitle.isEmpty || newSongArtist.isEmpty || newSongURL.isEmpty)
                }
            }
        }
    }
}
