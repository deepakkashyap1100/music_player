import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

class SongTile extends StatelessWidget {
  final SongModel song;
  final VoidCallback onTap;

  const SongTile({super.key, required this.song, required this.onTap});

  String _formatDuration(int? ms) {
    if (ms == null) return '--:--';
    final duration = Duration(milliseconds: ms);
    final minutes = duration.inMinutes.toString().padLeft(1, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: QueryArtworkWidget(
          id: song.id,
          type: ArtworkType.AUDIO,
          artworkHeight: 50,
          artworkWidth: 50,
          artworkFit: BoxFit.cover,
          nullArtworkWidget: Container(
            height: 50,
            width: 50,
            color: const Color(0xFF2A2A2A),
            child: const Icon(Icons.music_note, color: Colors.white38),
          ),
        ),
      ),
      title: Text(
        song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        song.artist ?? 'Unknown Artist',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white54, fontSize: 13),
      ),
      trailing: Text(
        _formatDuration(song.duration),
        style: const TextStyle(color: Colors.white38, fontSize: 12),
      ),
    );
  }
}
