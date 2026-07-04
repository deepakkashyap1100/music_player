import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../services/audio_player_service.dart';
import '../widgets/song_tile.dart';
import '../widgets/mini_player.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = AudioPlayerService.instance;
  List<SongModel> _songs = [];
  List<SongModel> _filtered = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadSongs();
  }

  Future<void> _loadSongs() async {
    final songs = await _service.fetchSongs();
    setState(() {
      _songs = songs;
      _filtered = songs;
      _loading = false;
    });
  }

  void _onSearch(String value) {
    setState(() {
      _query = value;
      _filtered = _songs
          .where((s) =>
              s.title.toLowerCase().contains(value.toLowerCase()) ||
              (s.artist ?? '').toLowerCase().contains(value.toLowerCase()))
          .toList();
    });
  }

  Future<void> _playSong(SongModel song) async {
    final indexInQueue = _service.queue.indexOf(song);
    await _service.playFromQueue(indexInQueue == -1 ? 0 : indexInQueue);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PlayerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Library',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  IconButton(
                    onPressed: _loadSongs,
                    icon: const Icon(Icons.refresh, color: Colors.white70),
                  )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                onChanged: _onSearch,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search songs or artists',
                  hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(Icons.search, color: Colors.white38),
                  filled: true,
                  fillColor: const Color(0xFF242424),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _filtered.isEmpty
                      ? _emptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 90),
                          itemCount: _filtered.length,
                          itemBuilder: (context, index) {
                            final song = _filtered[index];
                            return SongTile(
                              song: song,
                              onTap: () => _playSong(song),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.music_off_rounded, size: 72, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
            _query.isEmpty
                ? 'No songs found on this device'
                : 'No results for "$_query"',
            style: const TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }
}
