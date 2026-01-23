import 'dart:async';

class SpotifySyncService {
  static final _controller = StreamController<SpotifyState>.broadcast();
  static Stream<SpotifyState> get stream => _controller.stream;

  static void startMockSync() {
    Timer.periodic(const Duration(seconds: 5), (timer) {
      final songs = [
        SpotifyState("Starboy", "The Weeknd", true),
        SpotifyState("Blinding Lights", "The Weeknd", true),
        SpotifyState("One Dance", "Drake", true),
        SpotifyState("Stay", "The Kid LAROI", true),
      ];
      _controller.add(songs[timer.tick % songs.length]);
    });
  }
}

class SpotifyState {
  final String title;
  final String artist;
  final bool isPlaying;

  SpotifyState(this.title, this.artist, this.isPlaying);
}
