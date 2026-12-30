import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import '../theme/app_theme.dart';

class LocalVideoPlayer extends StatefulWidget {
  final String path;
  const LocalVideoPlayer({super.key, required this.path});

  @override
  State<LocalVideoPlayer> createState() => _LocalVideoPlayerState();
}

class _LocalVideoPlayerState extends State<LocalVideoPlayer> {
  late final Player _player;
  late final VideoController _controller;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _player = Player();
    _controller = VideoController(_player);
    _openVideo();
  }

  Future<void> _openVideo() async {
    try {
      await _player.open(Media(widget.path), play: false);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  void didUpdateWidget(covariant LocalVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) _openVideo();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: _error == null
            ? Video(
                controller: _controller,
                controls: AdaptiveVideoControls,
                fit: BoxFit.contain,
              )
            : Container(
                color: AppColors.bg,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(16),
                child: const Text(
                  'Video açılamadı. Dosya taşınmış veya biçim desteklenmiyor olabilir.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
      ),
    );
  }
}
