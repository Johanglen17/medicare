import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoAsset;
  final bool inline;

  const VideoPlayerScreen({
    super.key,
    required this.videoAsset,
    this.inline = false,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    _videoController = VideoPlayerController.asset(widget.videoAsset);
    await _videoController.initialize();
    if (!mounted) return;
    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: !widget.inline,
      looping: false,
      allowFullScreen: !widget.inline,
      allowMuting: true,
      allowPlaybackSpeedChanging: true,
      placeholder: Container(
        color: Colors.black,
        child: const Center(child: CircularProgressIndicator()),
      ),
    );
    setState(() => _initialized = true);
  }

  @override
  void dispose() {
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
