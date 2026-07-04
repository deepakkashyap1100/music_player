import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import '../services/audio_player_service.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AudioPlayerService.instance;

    return Scaffold(
      body: SafeArea(
        child: ValueListenableBuilder<SongModel?>(
          valueListenable: service.currentSong,
          builder: (context, song, _) {
            if (song == null) {
              return const Center(
                child: Text('Nothing playing',
                    style: TextStyle(color: Colors.white54)),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.keyboard_arrow_down,
                            color: Colors.white, size: 32),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Text(
                          'Now Playing',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: QueryArtworkWidget(
                          id: song.id,
                          type: ArtworkType.AUDIO,
                          artworkHeight: 300,
                          artworkWidth: 300,
                          artworkFit: BoxFit.cover,
                          nullArtworkWidget: Container(
                            height: 300,
                            width: 300,
                            color: const Color(0xFF2A2A2A),
                            child: const Icon(Icons.music_note,
                                size: 100, color: Colors.white24),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    song.artist ?? 'Unknown Artist',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54, fontSize: 15),
                  ),
                  const SizedBox(height: 20),
                  StreamBuilder<Duration>(
                    stream: service.player.positionStream,
                    builder: (context, snapshot) {
                      final position = snapshot.data ?? Duration.zero;
                      final duration = service.player.duration ?? Duration.zero;
                      return ProgressBar(
                        progress: position,
                        total: duration,
                        baseBarColor: Colors.white24,
                        progressBarColor: const Color(0xFF1DB954),
                        thumbColor: const Color(0xFF1DB954),
                        timeLabelTextStyle: const TextStyle(color: Colors.white54),
                        onSeek: (d) => service.seek(d),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ValueListenableBuilder<bool>(
                        valueListenable: service.isShuffle,
                        builder: (context, shuffle, _) => IconButton(
                          icon: Icon(Icons.shuffle,
                              color: shuffle
                                  ? const Color(0xFF1DB954)
                                  : Colors.white54),
                          onPressed: service.toggleShuffle,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_previous_rounded,
                            color: Colors.white, size: 36),
                        onPressed: service.playPrevious,
                      ),
                      StreamBuilder<bool>(
                        stream: service.player.playingStream,
                        builder: (context, snapshot) {
                          final playing = snapshot.data ?? false;
                          return Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF1DB954),
                            ),
                            child: IconButton(
                              icon: Icon(
                                playing
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.black,
                                size: 40,
                              ),
                              onPressed: service.togglePlayPause,
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_next_rounded,
                            color: Colors.white, size: 36),
                        onPressed: service.playNext,
                      ),
                      ValueListenableBuilder<LoopMode>(
                        valueListenable: service.loopMode,
                        builder: (context, mode, _) => IconButton(
                          icon: Icon(
                            mode == LoopMode.one
                                ? Icons.repeat_one_rounded
                                : Icons.repeat_rounded,
                            color: mode == LoopMode.off
                                ? Colors.white54
                                : const Color(0xFF1DB954),
                          ),
                          onPressed: service.cycleLoopMode,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
