import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as p;
import '../models/song.dart';

class MusicProvider extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  List<Song> _songs = [];
  List<Song> _shuffledSongs = [];
  Song? _currentSong;
  bool _isPlaying = false;
  bool _isShuffled = false;
  LoopMode _loopMode = LoopMode.off;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isLoading = false;
  int _currentIndex = 0;

  List<Song> get songs => _isShuffled ? _shuffledSongs : _songs;
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  bool get isShuffled => _isShuffled;
  LoopMode get loopMode => _loopMode;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get isLoading => _isLoading;
  int get currentIndex => _currentIndex;
  double get progress {
    if (_duration.inMilliseconds == 0) return 0;
    return (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0);
  }

  MusicProvider() { _initPlayer(); }

  void _initPlayer() {
    _player.positionStream.listen((pos) { _position = pos; notifyListeners(); });
    _player.durationStream.listen((dur) { _duration = dur ?? Duration.zero; notifyListeners(); });
    _player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      if (state.processingState == ProcessingState.completed) _onSongComplete();
      notifyListeners();
    });
  }

  void _onSongComplete() {
    if (_loopMode == LoopMode.one) { _player.seek(Duration.zero); _player.play(); }
    else playNext();
  }

  Future<bool> _requestPermissions() async {
    if (Platform.isAndroid) {
      var audio = await Permission.audio.request();
      if (audio.isGranted) return true;
      var storage = await Permission.storage.request();
      return storage.isGranted;
    }
    return true;
  }

  Future<void> loadSongs() async {
    _isLoading = true;
    notifyListeners();
    try {
      if (!await _requestPermissions()) { _isLoading = false; notifyListeners(); return; }

      final seen = <String>{};
      final found = <Song>[];

      final dirs = [
        '/storage/emulated/0/Music',
        '/storage/emulated/0/Download',
        '/storage/emulated/0/Downloads',
        '/sdcard/Music',
        '/sdcard/Download',
      ];
      const exts = {'.mp3', '.flac', '.aac', '.m4a', '.ogg', '.wav', '.opus'};

      for (final dirPath in dirs) {
        final dir = Directory(dirPath);
        if (!await dir.exists()) continue;
        await for (final e in dir.list(recursive: true, followLinks: false)) {
          if (e is File) {
            final ext = p.extension(e.path).toLowerCase();
            if (exts.contains(ext)) {
              // Deduplicate by canonical path
              final canonical = e.path.toLowerCase().replaceAll('\\', '/');
              if (!seen.contains(canonical)) {
                seen.add(canonical);
                found.add(Song.fromFile(e));
              }
            }
          }
        }
      }

      found.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      _songs = found;
      _shuffledSongs = List.from(_songs)..shuffle();
    } catch (e) { debugPrint('Error loading: $e'); }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> playSong(Song song, {int? index}) async {
    try {
      _currentSong = song;
      _currentIndex = index ?? songs.indexOf(song);
      notifyListeners();
      await _player.setAudioSource(AudioSource.file(song.path));
      await _player.play();
    } catch (e) { debugPrint('Play error: $e'); }
  }

  Future<void> togglePlayPause() async =>
      _isPlaying ? await _player.pause() : await _player.play();

  Future<void> playNext() async {
    if (songs.isEmpty) return;
    final next = (_currentIndex + 1) % songs.length;
    await playSong(songs[next], index: next);
  }

  Future<void> playPrevious() async {
    if (songs.isEmpty) return;
    if (_position.inSeconds > 3) { await _player.seek(Duration.zero); return; }
    final prev = (_currentIndex - 1 + songs.length) % songs.length;
    await playSong(songs[prev], index: prev);
  }

  void toggleShuffle() {
    _isShuffled = !_isShuffled;
    if (_isShuffled) {
      _shuffledSongs = List.from(_songs)..shuffle();
      if (_currentSong != null) {
        _shuffledSongs.remove(_currentSong);
        _shuffledSongs.insert(0, _currentSong!);
        _currentIndex = 0;
      }
    } else {
      if (_currentSong != null) _currentIndex = _songs.indexOf(_currentSong!);
    }
    notifyListeners();
  }

  void toggleLoopMode() {
    switch (_loopMode) {
      case LoopMode.off: _loopMode = LoopMode.all; break;
      case LoopMode.all: _loopMode = LoopMode.one; break;
      case LoopMode.one: _loopMode = LoopMode.off; break;
    }
    notifyListeners();
  }

  Future<void> seekTo(double value) async =>
      await _player.seek(Duration(milliseconds: (value * _duration.inMilliseconds).toInt()));

  Future<void> seekBySeconds(int seconds) async {
    final np = _position + Duration(seconds: seconds);
    if (np < Duration.zero) await _player.seek(Duration.zero);
    else if (np > _duration) await playNext();
    else await _player.seek(np);
  }

  String formatDuration(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  void dispose() { _player.dispose(); super.dispose(); }
}
