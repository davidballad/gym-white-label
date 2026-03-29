import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/gym_colors.dart';
import '../../domain/entities/video_entity.dart';

class VideoPlayerPage extends StatefulWidget {
  final VideoEntity video;
  const VideoPlayerPage({super.key, required this.video});

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    if (widget.video.videoUrl.isEmpty) return;
    
    _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl));
    await _videoPlayerController.initialize();
    
    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: true,
      looping: false,
      aspectRatio: _videoPlayerController.value.aspectRatio,
      materialProgressColors: ChewieProgressColors(
        playedColor: GymColors.primary,
        handleColor: GymColors.primary,
        backgroundColor: Colors.white24,
        bufferedColor: Colors.white10,
      ),
      deviceOrientationsAfterFullScreen: [DeviceOrientation.portraitUp],
      placeholder: Container(color: Colors.black),
      errorBuilder: (context, errorMessage) {
        return Center(
          child: Text(
            errorMessage,
            style: const TextStyle(color: Colors.white),
          ),
        );
      },
    );
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.cast_connected_rounded, color: Colors.white, size: 20),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Screen mirroring coming soon')),
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: screenHeight * 0.55,
                  minHeight: 240,
                ),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: _chewieController != null && _chewieController!.videoPlayerController.value.isInitialized
                      ? Chewie(controller: _chewieController!)
                      : const Center(child: CircularProgressIndicator(color: GymColors.primary)),
                ),
              ),
              
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: GymColors.background,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCategoryBadge(),
                          const SizedBox(height: 24),
                          Text(
                            widget.video.title.toUpperCase(),
                            style: GoogleFonts.outfit(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: GymColors.textPrimary,
                              height: 1.1,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildMetadataRow(),
                          const SizedBox(height: 48),
                          _buildSectionHeader('CLASS DETAILS'),
                          const SizedBox(height: 16),
                          Text(
                            widget.video.description,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: GymColors.textSecondary,
                              height: 1.8,
                            ),
                          ),
                          const SizedBox(height: 64),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategoryBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: GymColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: GymColors.primary.withOpacity(0.2)),
      ),
      child: Text(
        widget.video.category.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: GymColors.primary,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildMetadataRow() {
    return Row(
      children: [
        Icon(Icons.person_pin_circle_rounded, color: GymColors.primary, size: 16),
        const SizedBox(width: 8),
        Text(
          widget.video.instructorName.toUpperCase(),
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: GymColors.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(width: 16),
        Container(width: 4, height: 4, decoration: BoxDecoration(color: GymColors.surfaceVariant, shape: BoxShape.circle)),
        const SizedBox(width: 16),
        Icon(Icons.schedule_rounded, color: GymColors.textSecondary, size: 16),
        const SizedBox(width: 8),
        Text(
          '${(widget.video.durationSeconds / 60).floor()} MIN',
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: GymColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        fontSize: 11,
        fontWeight: FontWeight.w900,
        color: GymColors.primary,
        letterSpacing: 2,
      ),
    );
  }
}
