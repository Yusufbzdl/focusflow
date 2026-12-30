import 'dart:async';
import 'package:flutter/material.dart';
import '../models/fitness_models.dart';
import '../theme/app_theme.dart';

/// Smooth animated multi-frame exercise demonstration player
/// (loops start/peak position frames from open-source exercise imagery like a GIF/video)
class ExerciseDemoPlayer extends StatefulWidget {
  final Exercise exercise;
  final double height;

  const ExerciseDemoPlayer({
    super.key,
    required this.exercise,
    this.height = 220,
  });

  @override
  State<ExerciseDemoPlayer> createState() => _ExerciseDemoPlayerState();
}

class _ExerciseDemoPlayerState extends State<ExerciseDemoPlayer> {
  int _frameIndex = 0;
  bool _playing = true;
  int _intervalMs = 1100;
  Timer? _timer;

  List<String> get _frames {
    final urls = <String>[];
    if (widget.exercise.imageUrl != null &&
        widget.exercise.imageUrl!.isNotEmpty) {
      urls.add(widget.exercise.imageUrl!);
      // free-exercise-db has 0.jpg and 1.jpg for every movement!
      if (widget.exercise.imageUrl!.endsWith('/0.jpg')) {
        urls.add(widget.exercise.imageUrl!.replaceFirst('/0.jpg', '/1.jpg'));
      }
    }
    return urls;
  }

  @override
  void initState() {
    super.initState();
    _startLoop();
  }

  @override
  void didUpdateWidget(covariant ExerciseDemoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise.id != widget.exercise.id) {
      _frameIndex = 0;
    }
  }

  void _startLoop() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: _intervalMs), (_) {
      if (!mounted || !_playing || _frames.length < 2) return;
      setState(() => _frameIndex = (_frameIndex + 1) % _frames.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frames = _frames;

    if (frames.isEmpty) {
      return Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.play_circle_outline_rounded,
              size: 48,
              color: AppColors.volt,
            ),
            SizedBox(height: 8),
            Text(
              'Bu harekette henüz görsel yok. Açık hareket kütüphanesini ekleyebilirsin.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: widget.height,
        width: double.infinity,
        color: AppColors.bg,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 360),
              child: Image.network(
                frames[_frameIndex],
                key: ValueKey(frames[_frameIndex]),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(
                    Icons.fitness_center_rounded,
                    size: 44,
                    color: AppColors.textMuted,
                  ),
                ),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.volt,
                    ),
                  );
                },
                semanticLabel: '${widget.exercise.nameTr} hareket görseli',
              ),
            ),
            // Top subtle badge
            Positioned(
              left: 10,
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xCC090B0E),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _playing ? AppColors.volt : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'GÖRSEL ${_frameIndex + 1}/${frames.length}',
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom control bar
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => setState(() => _playing = !_playing),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xDD090B0E),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.borderStrong),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: AppColors.volt,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _playing ? 'Duraklat' : 'Oynat',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (frames.length > 1)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => setState(
                            () => _frameIndex =
                                (_frameIndex - 1 + frames.length) %
                                frames.length,
                          ),
                          icon: const Icon(Icons.skip_previous_rounded),
                          color: Colors.white,
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Önceki görsel',
                        ),
                        IconButton(
                          onPressed: () => setState(
                            () =>
                                _frameIndex = (_frameIndex + 1) % frames.length,
                          ),
                          icon: const Icon(Icons.skip_next_rounded),
                          color: Colors.white,
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Sonraki görsel',
                        ),
                      ],
                    ),
                  if (frames.length > 1)
                    InkWell(
                      onTap: () {
                        setState(() {
                          _intervalMs = _intervalMs == 1100
                              ? 700
                              : _intervalMs == 700
                              ? 1600
                              : 1100;
                        });
                        _startLoop();
                      },
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xDD090B0E),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.borderStrong),
                        ),
                        child: Text(
                          _intervalMs == 700
                              ? '1.5× Hız'
                              : _intervalMs == 1600
                              ? '0.7× Yavaş'
                              : '1× Normal',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cyan,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
