import 'package:flutter/material.dart';
import '../services/audio_player_service.dart';

class PermissionScreen extends StatefulWidget {
  final VoidCallback onGranted;
  const PermissionScreen({super.key, required this.onGranted});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _requesting = false;
  bool _deniedOnce = false;

  Future<void> _requestPermission() async {
    setState(() => _requesting = true);
    final granted = await AudioPlayerService.requestAudioPermission();
    setState(() {
      _requesting = false;
      _deniedOnce = !granted;
    });
    if (granted) widget.onGranted();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.library_music_rounded,
                  size: 96, color: Color(0xFF1DB954)),
              const SizedBox(height: 24),
              const Text(
                'Access Your Music',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(height: 12),
              const Text(
                'This app needs permission to read audio files stored on your device so it can build your music library.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1DB954),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: _requesting ? null : _requestPermission,
                  child: _requesting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Grant Permission',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                ),
              ),
              if (_deniedOnce) ...[
                const SizedBox(height: 16),
                const Text(
                  'Permission was denied. Please enable it from app settings.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
