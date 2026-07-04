import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';

/// Central singleton service that owns the audio player,
/// the current queue, and playback state. Screens listen to
/// this via the ValueNotifiers / Streams it exposes.
class AudioPlayerService {
  AudioPlayerService._internal();
  static final AudioPlayerService instance = AudioPlayerService._internal();

  final AudioPlayer player = AudioPlayer();
  final OnAudioQuery audioQuery = OnAudioQuery();

  List<SongModel> queue = [];
  int currentIndex = 0;

  final ValueNotifier<SongModel?> currentSong = ValueNotifier(null);
  final ValueNotifier<bool> isShuffle = ValueNotifier(false);
  final ValueNotifier<LoopMode> loopMode = ValueNotifier(LoopMode.off);

  bool _listenersAttached = false;

  /// Requests (or checks) the runtime permission needed to read audio
  /// files from the device. Works across Android versions (13+ uses
  /// READ_MEDIA_AUDIO, older versions use READ_EXTERNAL_STORAGE / storage).
  static Future<bool> checkAudioPermission() async {
    if (Platform.isAndroid) {
      final audioStatus = await Permission.audio.status;
      if (audioStatus.isGranted) return true;
      final storageStatus = await Permission.storage.status;
      return storageStatus.isGranted;
    }
    return true;
  }

  static Future<bool> requestAudioPermission() async {
    if (Platform.isAndroid) {
      final audio = await Permission.audio.request();
      if (audio.isGranted) return true;
      final storage = await Permission.storage.request();
      return storage.isGranted;
    }
    return true;
  }

  Future<List<SongModel>> fetchSongs() async {
    final songs = await audioQuery.querySongs(
      sortType: SongSortType.TITLE,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );
    // Filter out very short clips / system sounds under 15s.
    queue = songs.where((s) => (s.duration ?? 0) > 15000).toList();
    return queue;
  }

  void _attachListenersOnce() {
    if (_listenersAttached) return;
    _listenersAttached = true;
    player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        playNext();
      }
    });
  }

  Future<void> playFromQueue(int index) async {
    if (queue.isEmpty || index < 0 || index >= queue.length) return;
    _attachListenersOnce();
    currentIndex = index;
    final song = queue[index];
    currentSong.value = song;
    try {
      await player.setFilePath(song.data);
      await player.play();
    } catch (e) {
      debugPrint('Error playing song: $e');
    }
  }

  Future<void> togglePlayPause() async {
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  Future<void> playNext() async {
    if (queue.isEmpty) return;
    if (isShuffle.value) {
      currentIndex = (currentIndex + (1 + (queue.length > 1 ? 1 : 0))) %
          queue.length; // simple pseudo-shuffle step
      currentIndex = (currentIndex + queue.length) % queue.length;
    } else {
      currentIndex = (currentIndex + 1) % queue.length;
    }
    await playFromQueue(currentIndex);
  }

  Future<void> playPrevious() async {
    if (queue.isEmpty) return;
    // If more than 3 seconds into the song, restart it instead of going back.
    if (player.position.inSeconds > 3) {
      await player.seek(Duration.zero);
      return;
    }
    currentIndex = (currentIndex - 1 + queue.length) % queue.length;
    await playFromQueue(currentIndex);
  }

  void toggleShuffle() {
    isShuffle.value = !isShuffle.value;
  }

  void cycleLoopMode() {
    switch (loopMode.value) {
      case LoopMode.off:
        loopMode.value = LoopMode.all;
        break;
      case LoopMode.all:
        loopMode.value = LoopMode.one;
        break;
      case LoopMode.one:
      default:
        loopMode.value = LoopMode.off;
        break;
    }
    player.setLoopMode(loopMode.value);
  }

  Future<void> seek(Duration position) => player.seek(position);

  void dispose() {
    player.dispose();
  }
}
