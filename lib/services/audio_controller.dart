import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// مقطع صوتي في قائمة التشغيل المتصل.
@immutable
class AudioTrack {
  const AudioTrack({
    required this.url,
    required this.title,
    required this.ayahNumber,
  });

  final String url;
  final String title;
  final int ayahNumber;
}

/// مشغّل التلاوة: آية واحدة أو سورة كاملة متصلة، مع تتبّع الآية الشغالة.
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

  List<AudioTrack> _queue = const <AudioTrack>[];
  int _queueIndex = 0;
  bool _isContinuous = false;
  bool _advancing = false;
  int? _currentSurahNumber;

  String? get currentUrl => _currentUrl;

  String get currentTitle => _currentTitle;

  bool get isLoading => _isLoading;

  bool get isPlaying => _isPlaying;

  String? get error => _error;

  bool get isContinuous => _isContinuous;

  int? get currentSurahNumber => _currentSurahNumber;

  /// رقم الآية الشغالة (أو آخر آية اتشغلت) في السورة.
  int? get currentAyahNumber =>
      _isContinuous && _queue.isNotEmpty && _queueIndex < _queue.length
          ? _queue[_queueIndex].ayahNumber
          : _singleAyahNumber;
  int? _singleAyahNumber;

  bool isCurrentUrl(String? url) => url != null && _currentUrl == url;

  bool isCurrentAyah(int ayahNumber) => currentAyahNumber == ayahNumber;

  Stream<Duration> get positionStream => _player.positionStream;

  Stream<Duration?> get durationStream => _player.durationStream;

  Duration get position => _player.position;

  Duration get duration => _player.duration ?? Duration.zero;

  bool get isLooping => _player.loopMode == LoopMode.one;

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> resume() async {
    if (_currentUrl == null) {
      return;
    }
    if (_player.processingState == ProcessingState.completed) {
      await _player.seek(Duration.zero);
    }
    unawaited(_player.play());
  }

  Future<void> toggleLoop() async {
    await _player.setLoopMode(isLooping ? LoopMode.off : LoopMode.one);
    notifyListeners();
  }

  /// تشغيل آية واحدة (وضع آية بآية).
  Future<void> toggle({
    required String url,
    required String title,
    int? ayahNumber,
    int? surahNumber,
  }) async {
    if (_currentUrl == url && !_isContinuous) {
      if (_isPlaying) {
        await _player.pause();
      } else {
        unawaited(_player.play());
      }
      return;
    }
    _queue = const <AudioTrack>[];
    _isContinuous = false;
    _advancing = false;
    _singleAyahNumber = ayahNumber;
    _currentSurahNumber = surahNumber;
    await _start(url: url, title: title);
  }

  /// تشغيل السورة كاملة متصلة بدءًا من آية معيّنة.
  Future<void> playContinuous({
    required List<AudioTrack> tracks,
    required int startIndex,
    int? surahNumber,
  }) async {
    if (tracks.isEmpty) {
      return;
    }
    _queue = tracks;
    _isContinuous = true;
    _advancing = false;
    _singleAyahNumber = null;
    _currentSurahNumber = surahNumber;
    _queueIndex = startIndex.clamp(0, tracks.length - 1);
    final AudioTrack track = _queue[_queueIndex];
    await _start(url: track.url, title: track.title);
  }

  Future<void> stop() async {
    await _player.stop();
    _queue = const <AudioTrack>[];
    _isContinuous = false;
    _advancing = false;
    _singleAyahNumber = null;
    _currentSurahNumber = null;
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
    if (playerState.processingState == ProcessingState.completed) {
      if (_isLoading || !_isContinuous || isLooping || _advancing) {
        return;
      }
      if (_queueIndex >= _queue.length ||
          _queue[_queueIndex].url != _currentUrl) {
        return;
      }
      if (_queueIndex + 1 >= _queue.length) {
        _isPlaying = false;
        notifyListeners();
        return;
      }
      _advancing = true;
      _queueIndex += 1;
      final AudioTrack track = _queue[_queueIndex];
      unawaited(
        _start(url: track.url, title: track.title)
            .whenComplete(() => _advancing = false),
      );
      return;
    }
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
