import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// مشغّل التلاوة: حالة واحدة للتطبيق كله (آية شغالة، تحميل، خطأ).
class AudioController extends ChangeNotifier {
  AudioController() {
    _player.playerStateStream.listen(_onPlayerState);
  }

  final AudioPlayer _player = AudioPlayer();

  String? _currentUrl;
  String _currentTitle = '';
  bool _isLoading = false;
  bool _isPlaying = false;
  String? _error;

  String? get currentUrl => _currentUrl;

  String get currentTitle => _currentTitle;

  bool get isLoading => _isLoading;

  bool get isPlaying => _isPlaying;

  String? get error => _error;

  bool isCurrentUrl(String? url) => url != null && _currentUrl == url;

  Stream<Duration> get positionStream => _player.positionStream;

  Stream<Duration?> get durationStream => _player.durationStream;

  Duration get position => _player.position;

  Duration get duration => _player.duration ?? Duration.zero;

  bool get isLooping => _player.loopMode == LoopMode.one;

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> toggleLoop() async {
    await _player.setLoopMode(isLooping ? LoopMode.off : LoopMode.one);
    notifyListeners();
  }

  Future<void> toggle({required String url, required String title}) async {
    if (_currentUrl == url) {
      if (_isPlaying) {
        await _player.pause();
      } else {
        unawaited(_player.play());
      }
      return;
    }
    await _start(url: url, title: title);
  }

  Future<void> stop() async {
    await _player.stop();
    _currentUrl = null;
    _currentTitle = '';
    _isPlaying = false;
    _error = null;
    notifyListeners();
  }

  Future<void> _start({required String url, required String title}) async {
    _isLoading = true;
    _error = null;
    _currentUrl = url;
    _currentTitle = title;
    notifyListeners();
    try {
      await _player.stop();
      await _player.setUrl(url);
      unawaited(_player.play());
    } catch (_) {
      _error = 'مش قادر يشغّل التلاوة. اتأكد من الاتصال وجرّب تاني.';
      _isPlaying = false;
      _currentUrl = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _onPlayerState(PlayerState playerState) {
    final bool playing = playerState.playing &&
        playerState.processingState != ProcessingState.completed;
    if (playing == _isPlaying) {
      return;
    }
    _isPlaying = playing;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }
}
