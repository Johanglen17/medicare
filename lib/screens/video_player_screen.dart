import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../services/media_activity_tracker.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoAsset;
  final bool inline;
  final String? title;

  const VideoPlayerScreen({
    super.key,
    required this.videoAsset,
    this.inline = false,
    this.title,
  });

  @override
  State<VideoPlayerScreen> createState() => VideoPlayerScreenState();
}

class VideoPlayerScreenState extends State<VideoPlayerScreen>
    with WidgetsBindingObserver {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool _initialized = false;
  late MediaActivityTracker _tracker;
  bool _ended = false;

  void enterFullScreen() => _chewieController?.enterFullScreen();

  MediaActivityTracker _createTracker() => MediaActivityTracker(
    mediaId: Uri.encodeComponent(widget.videoAsset),
    title: widget.title ?? widget.videoAsset,
    kind: MediaKind.video,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tracker = _createTracker();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null) {
      _tracker.setForeground(lifecycle == AppLifecycleState.resumed);
    }
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    _videoController = VideoPlayerController.asset(widget.videoAsset);
    await _videoController.initialize();
    if (!mounted) return;
    _videoController.addListener(_trackPlayback);
    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: !widget.inline,
      looping: false,
      allowFullScreen: true,
      aspectRatio: _videoController.value.aspectRatio,
      deviceOrientationsOnEnterFullScreen: const [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ],
      materialProgressColors: ChewieProgressColors(
        playedColor: const Color(0xFFE84393),
        handleColor: Colors.white,
        bufferedColor: Colors.white38,
        backgroundColor: Colors.white12,
      ),
      allowMuting: true,
      allowPlaybackSpeedChanging: true,
      placeholder: Container(
        color: Colors.black,
        child: const Center(child: CircularProgressIndicator()),
      ),
    );
    setState(() => _initialized = true);
  }

  void _trackPlayback() {
    final value = _videoController.value;
    if (_ended && value.isPlaying) {
      _tracker = _createTracker();
      _ended = false;
    }
    if (_ended) return;
    _tracker.sample(
      position: value.position,
      duration: value.duration,
      playing: value.isPlaying,
      buffering: value.isBuffering,
      speed: value.playbackSpeed,
    );
    if (value.isCompleted) {
      _tracker.close();
      _ended = true;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _tracker.setForeground(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (!_ended) _tracker.close();
    _videoController.removeListener(_trackPlayback);
    _videoController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.inline) {
      return _initialized
          ? Chewie(controller: _chewieController!)
          : const Center(child: CircularProgressIndicator());
    }
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Training Video'),
      ),
      body: Center(
        child: _initialized
            ? Chewie(controller: _chewieController!)
            : const CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}
