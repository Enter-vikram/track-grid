import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';

class SpotifySyncService {
  static const MethodChannel _channel = MethodChannel('track_grid/spotify');
  static final _controller = StreamController<SpotifyState?>.broadcast();
  static Stream<SpotifyState?> get stream => _controller.stream;
  
  static SpotifyState? _currentState;
  static Timer? _connectionTimer;

  static Future<void> connect() async {
    try {
      final result = await _channel.invokeMethod('connectSpotify');
      if (result == true) {
        _startListening();
      }
    } catch (e) {
      _controller.add(null);
    }
  }

  static void _startListening() {
    _connectionTimer?.cancel();
    _connectionTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      try {
        final result = await _channel.invokeMethod('getCurrentPlayback');
        if (result != null) {
          final data = Map<String, dynamic>.from(result);
          final state = SpotifyState(
            data['title'] ?? '',
            data['artist'] ?? '',
            data['isPlaying'] ?? false,
          );
          _currentState = state;
          _controller.add(state);
        } else {
          _currentState = null;
          _controller.add(null);
        }
      } catch (e) {
        _controller.add(_currentState);
      }
    });
  }

  static Future<void> togglePlayback() async {
    try {
      await _channel.invokeMethod('togglePlayback');
    } catch (e) {
      // Silent error handling
    }
  }

  static void dispose() {
    _connectionTimer?.cancel();
    _controller.close();
  }
}

class SpotifyState {
  final String title;
  final String artist;
  final bool isPlaying;

  SpotifyState(this.title, this.artist, this.isPlaying);
}
