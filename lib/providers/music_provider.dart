// lib/providers/music_provider.dart
import 'package:flutter/foundation.dart';
import '../models/song.dart';
import '../services/audio_service.dart';
import '../services/audio_file_service.dart';

class MusicProvider with ChangeNotifier {
  final AudioPlayerService _audioService = AudioPlayerService();
  final AudioFileService _audioFileService = AudioFileService();

  List<Song> _songs = [];
  List<Song> _currentPlaylist = [];
  Song? _currentSong;
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  String _errorMessage = '';

  // Getters
  List<Song> get songs => _songs;
  List<Song> get currentPlaylist => _currentPlaylist;
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  Duration get currentPosition => _currentPosition;
  Duration get totalDuration => _totalDuration;
  String get errorMessage => _errorMessage;
  AudioPlayerService get audioService => _audioService;

  MusicProvider() {
    _initializePlayer();
  }

  void _initializePlayer() {
    _audioService.positionStream.listen((position) {
      _currentPosition = position;
      notifyListeners();
    });

    _audioService.durationStream.listen((duration) {
      _totalDuration = duration ?? Duration.zero;

      // Update the current song's duration if it's zero
      if (_currentSong != null && _currentSong!.duration == Duration.zero && duration != null) {
        _updateSongDuration(_currentSong!, duration);
      }

      notifyListeners();
    });

    _audioService.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      notifyListeners();
    });
  }

  void _updateSongDuration(Song song, Duration duration) {
    final index = _songs.indexWhere((s) => s.id == song.id);
    if (index != -1) {
      _songs[index] = Song(
        id: song.id,
        title: song.title,
        artist: song.artist,
        album: song.album,
        albumArt: song.albumArt,
        filePath: song.filePath,
        duration: duration,
        fileSize: song.fileSize,
      );

      if (_currentSong?.id == song.id) {
        _currentSong = _songs[index];
      }
    }
  }

  Future<void> loadSongsFromDevice() async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _songs = await _audioFileService.getAudioFiles();

      if (_songs.isEmpty) {
        _errorMessage = 'No audio files found on your device. Try picking files manually.';
      }
    } catch (e) {
      _errorMessage = 'Error loading songs: $e';
      print('Error loading songs: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> pickAndLoadSongs() async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      final pickedSongs = await _audioFileService.pickAudioFiles();
      if (pickedSongs.isNotEmpty) {
        _songs.addAll(pickedSongs);
        // Remove duplicates based on file path
        _songs = _songs.toSet().toList();
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Error picking songs: $e';
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> playSong(Song song) async {
    try {
      _currentSong = song;
      await _audioService.playSong(song.filePath);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error playing song: $e';
      notifyListeners();
      rethrow;
    }
  }

  // ... rest of the methods remain the same
  Future<void> playPlaylist(List<Song> playlist, {int startIndex = 0}) async {
    _currentPlaylist = playlist;
    if (playlist.isNotEmpty) {
      await playSong(playlist[startIndex]);
    }
  }

  Future<void> pause() async {
    await _audioService.pause();
  }

  Future<void> resume() async {
    await _audioService.resume();
  }

  Future<void> seek(Duration position) async {
    await _audioService.seek(position);
  }

  void togglePlayPause() {
    if (_isPlaying) {
      pause();
    } else {
      resume();
    }
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}