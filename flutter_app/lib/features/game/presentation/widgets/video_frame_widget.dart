import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoFrameWidget extends StatefulWidget {
  final String assetPath;

  const VideoFrameWidget({super.key, required this.assetPath});

  @override
  State<VideoFrameWidget> createState() => _VideoFrameWidgetState();
}

class _VideoFrameWidgetState extends State<VideoFrameWidget> {
  VideoPlayerController? _controller;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    debugPrint('[VFW] initController: ${widget.assetPath}');
    _controller = VideoPlayerController.asset(widget.assetPath);
    _controller!.setLooping(true);
    _controller!.setVolume(0);
    _controller!.initialize().then((_) {
      if (!mounted) return;
      debugPrint('[VFW] initialized OK: ${widget.assetPath}');
      _controller!.play();
      setState(() {});
    }).catchError((Object error, StackTrace stack) {
      if (!mounted) return;
      _hasError = true;
      debugPrint('[VFW] initialize ERROR: $error');
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    if (_hasError) {
      return const SizedBox.shrink();
    }

    if (controller != null && controller.value.isInitialized) {
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.fill,
          child: SizedBox(
            width: controller.value.size.width,
            height: controller.value.size.height,
            child: VideoPlayer(controller),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
