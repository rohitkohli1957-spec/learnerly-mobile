import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../models/course.dart';
import '../theme/app_theme.dart';

class LessonPlayerScreen extends StatefulWidget {
  const LessonPlayerScreen({
    super.key,
    required this.course,
    required this.lesson,
    required this.onComplete,
  });

  final Course course;
  final Lesson lesson;
  final Future<void> Function(String, String) onComplete;

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  late final YoutubePlayerController _controller;
  bool _marked = false;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.lesson.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        controlsVisibleAtStart: true,
        forceHD: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => YoutubePlayerBuilder(
    player: YoutubePlayer(controller: _controller, aspectRatio: 16 / 9),
    builder:
        (context, player) => OrientationBuilder(
          builder: (context, orientation) {
            final isLandscape = orientation == Orientation.landscape;
            return Scaffold(
              appBar:
                  isLandscape
                      ? null
                      : AppBar(title: const Text('Now learning')),
              body: ListView(
                children: [
                  player,
                  if (!isLandscape) ...[
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.course.title,
                            style: const TextStyle(
                              color: AppTheme.brand,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.lesson.title,
                            style: const TextStyle(
                              fontSize: 25,
                              height: 1.15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.lesson.description.isEmpty
                                ? 'Watch the lesson, then mark it complete to update your progress.'
                                : widget.lesson.description,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed:
                                  _marked
                                      ? null
                                      : () async {
                                        await widget.onComplete(
                                          widget.course.id,
                                          widget.lesson.id,
                                        );
                                        if (mounted) {
                                          setState(() => _marked = true);
                                        }
                                      },
                              icon: Icon(
                                _marked
                                    ? Icons.check_rounded
                                    : Icons.check_circle_outline_rounded,
                              ),
                              label: Text(
                                _marked
                                    ? 'Lesson completed'
                                    : 'Mark lesson complete',
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Up next in this course',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          ...widget.course.lessons
                              .where((lesson) => lesson.id != widget.lesson.id)
                              .map(
                                (lesson) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(
                                    Icons.play_circle_outline_rounded,
                                    color: AppTheme.brand,
                                  ),
                                  title: Text(
                                    lesson.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(lesson.duration),
                                  onTap:
                                      () => Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (_) => LessonPlayerScreen(
                                                course: widget.course,
                                                lesson: lesson,
                                                onComplete: widget.onComplete,
                                              ),
                                        ),
                                      ),
                                ),
                              ),
                          const SizedBox(height: 12),
                          Text(
                            'Playback is provided by YouTube. Availability, ads and embedding permissions are controlled by YouTube and each video owner.',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
  );
}
