import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/theme/gym_colors.dart';
import '../../domain/entities/video_entity.dart';
import '../bloc/vod_bloc.dart';
import 'video_player_page.dart';

class VideoGalleryPage extends StatelessWidget {
  const VideoGalleryPage({super.key});

  final List<String> _displayCategories = const [
    'Strength',
    'Pilates',
    'Flexibility',
    'Recovery'
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VodBloc, VodState>(
      builder: (context, state) {
        final selectedCat = state is VodLoaded ? state.selectedCategory : 'All';

        return PopScope(
          canPop: selectedCat == 'All',
          onPopInvokedWithResult: (bool didPop, dynamic result) {
            if (didPop) return;
            context
                .read<VodBloc>()
                .add(const LoadVideosRequested(category: 'All'));
          },
          child: Scaffold(
            backgroundColor: GymColors.background,
            appBar: AppBar(
              title: Text('ON-DEMAND',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w900, fontSize: 18)),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios, size: 20),
                onPressed: () {
                  if (selectedCat != 'All') {
                    context
                        .read<VodBloc>()
                        .add(const LoadVideosRequested(category: 'All'));
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
            ),
            body: Column(
              children: [
                const SizedBox(height: 24),
                _buildCategorySelector(context, selectedCat),
                const SizedBox(height: 24),
                Expanded(
                  child: _buildMainContent(state),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainContent(VodState state) {
    if (state is VodLoading) {
      return const Center(
          child: CircularProgressIndicator(color: GymColors.primary));
    }
    if (state is VodLoaded) {
      final allVideos = state.videos;
      final selectedCat = state.selectedCategory;

      if (allVideos.isEmpty) {
        return _buildEmptyState();
      }

      if (selectedCat != 'All') {
        final filteredVideos = allVideos
            .where((v) => v.category.toLowerCase() == selectedCat.toLowerCase())
            .toList();

        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          physics: const BouncingScrollPhysics(),
          children: [
            _buildSectionHeader(selectedCat),
            const SizedBox(height: 16),
            _buildHorizontalCarousel(filteredVideos),
            const SizedBox(height: 48),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'DISCOVER MORE',
                style: GoogleFonts.outfit(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: GymColors.textSecondary,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ..._displayCategories
                .where((c) => c != selectedCat)
                .map((cat) =>
                    _CategoryShelfRow(category: cat, allVideos: allVideos)),
          ],
        );
      }

      return ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        physics: const BouncingScrollPhysics(),
        children: _displayCategories.map((cat) {
          return _CategoryShelfRow(category: cat, allVideos: allVideos);
        }).toList(),
      );
    }
    if (state is VodError) {
      return Center(
          child: Text(state.message,
              style: const TextStyle(color: GymColors.error)));
    }
    return const SizedBox.shrink();
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          color: GymColors.textPrimary,
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  Widget _buildHorizontalCarousel(List<VideoEntity> videos) {
    return SizedBox(
      height: 240,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: videos.length,
        itemBuilder: (context, index) {
          return _VideoCard(video: videos[index]);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.movie_filter_rounded,
              size: 64, color: Colors.white.withOpacity(0.05)),
          const SizedBox(height: 24),
          Text(
            'NO CLASSES AVAILABLE',
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: GymColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector(BuildContext context, String currentCategory) {
    final cats = ['All', ..._displayCategories];
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: cats.length,
        itemBuilder: (context, index) {
          final cat = cats[index];
          final isSelected = cat == currentCategory;
          return GestureDetector(
            onTap: () => context
                .read<VodBloc>()
                .add(LoadVideosRequested(category: cat)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: isSelected
                    ? GymColors.primary
                    : GymColors.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(50),
                border: Border.all(
                    color: isSelected
                        ? GymColors.primary
                        : Colors.white.withOpacity(0.05),
                    width: 1.5),
              ),
              child: Center(
                child: Text(
                  cat.toUpperCase(),
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: isSelected
                        ? GymColors.background
                        : GymColors.textPrimary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryShelfRow extends StatelessWidget {
  final String category;
  final List<VideoEntity> allVideos;
  const _CategoryShelfRow({required this.category, required this.allVideos});

  @override
  Widget build(BuildContext context) {
    final catVideos = allVideos
        .where((v) => v.category.toLowerCase() == category.toLowerCase())
        .toList();
    if (catVideos.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                category.toUpperCase(),
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: GymColors.textPrimary,
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  size: 14, color: Colors.white24),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 240,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: catVideos.length,
            itemBuilder: (context, index) {
              return _VideoCard(video: catVideos[index]);
            },
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _VideoCard extends StatefulWidget {
  final VideoEntity video;
  const _VideoCard({required this.video});

  @override
  State<_VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<_VideoCard> {
  late VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller =
        VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl))
          ..setLooping(true)
          ..setVolume(0)
          ..initialize().then((_) {
            if (mounted) {
              setState(() => _initialized = true);
              _controller.play();
            }
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => VideoPlayerPage(video: widget.video))),
      child: Container(
        width: 280,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: GymColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_initialized)
                      FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: _controller.value.size.width,
                          height: _controller.value.size.height,
                          child: VideoPlayer(_controller),
                        ),
                      )
                    else
                      Image.network(
                        widget.video.thumbnailUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Center(
                          child: Icon(Icons.movie_rounded,
                              color: Colors.white10, size: 40),
                        ),
                      ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.6)
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: GymColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'LIVE PREVIEW',
                          style: GoogleFonts.outfit(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: GymColors.background,
                              letterSpacing: 0.5),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${(widget.video.durationSeconds / 60).floor()}:${(widget.video.durationSeconds % 60).toString().padLeft(2, '0')}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.video.title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: GymColors.textPrimary,
                  letterSpacing: -0.2),
            ),
            const SizedBox(height: 4),
            Text(
              widget.video.instructorName.toUpperCase(),
              style: GoogleFonts.outfit(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GymColors.primary,
                  letterSpacing: 1),
            ),
          ],
        ),
      ),
    );
  }
}
