import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/theme/gym_colors.dart';
import '../bloc/admin_bloc.dart';

class VideoUploadPage extends StatefulWidget {
  const VideoUploadPage({super.key});

  @override
  State<VideoUploadPage> createState() => _VideoUploadPageState();
}

class _VideoUploadPageState extends State<VideoUploadPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _instructorController = TextEditingController();

  String _category = 'Pilates';
  Uint8List? _videoBytes;
  String? _videoFileName;
  int _durationSeconds = 0;
  Uint8List? _thumbBytes;
  bool _isUploading = false;
  bool _isAnalyzing = false;

  final List<String> _categories = [
    'Strength',
    'Pilates',
    'Flexibility',
    'Recovery'
  ];

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);

    if (video != null) {
      setState(() => _isAnalyzing = true);
      try {
        final bytes = await video.readAsBytes();
        final tempController =
            VideoPlayerController.networkUrl(Uri.parse(video.path));
        await tempController.initialize();
        final duration = tempController.value.duration.inSeconds;
        await tempController.dispose();

        setState(() {
          _videoBytes = bytes;
          _videoFileName = video.name;
          _durationSeconds = duration;
        });
      } catch (e) {
        debugPrint('Error analyzing video: $e');
      } finally {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  Future<void> _pickThumbnail() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _thumbBytes = bytes;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || _videoBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please fill all fields and select a video')),
      );
      return;
    }

    context.read<AdminBloc>().add(
          UploadVideoRequested(
            title: _titleController.text,
            description: _descController.text,
            category: _category,
            instructorName: _instructorController.text,
            durationSeconds: _durationSeconds,
            videoBytes: _videoBytes!,
            videoFileName: _videoFileName!,
            thumbBytes: _thumbBytes,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AdminBloc, AdminState>(
      listener: (context, state) {
        if (state is AdminLoading) {
          setState(() => _isUploading = true);
        } else {
          setState(() => _isUploading = false);
        }

        if (state is AdminVideoUploadSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Content published successfully!'),
                backgroundColor: GymColors.success),
          );
          Navigator.pop(context);
        }

        if (state is AdminError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(state.message), backgroundColor: GymColors.error),
          );
        }
      },
      child: Scaffold(
        backgroundColor: GymColors.background,
        appBar: AppBar(
          title: Text('PUBLISH CONTENT',
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w900, fontSize: 18)),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionHeader('CONTENT DETAILS'),
                const SizedBox(height: 24),
                _buildTextField('TITLE', _titleController, hint: 'e.g. Morning Flow'),
                const SizedBox(height: 24),
                _buildTextField('DESCRIPTION', _descController,
                    maxLines: 4, hint: 'Briefly describe the workout...'),
                const SizedBox(height: 24),
                _buildTextField('INSTRUCTOR', _instructorController, hint: 'e.g. Sarah Jenkins'),
                const SizedBox(height: 32),
                
                _buildSectionHeader('METADATA'),
                const SizedBox(height: 20),
                _buildCategorySelector(),
                const SizedBox(height: 24),
                _buildDurationPanel(),
                const SizedBox(height: 48),

                _buildSectionHeader('ASSETS'),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _FilePickerCard(
                        label: 'VIDEO',
                        fileName: _videoFileName,
                        icon: Icons.play_circle_outline_rounded,
                        onTap: _pickVideo,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _FilePickerCard(
                        label: 'POSTER',
                        fileName: _thumbBytes != null ? 'Selected' : null,
                        icon: Icons.image_outlined,
                        onTap: _pickThumbnail,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 64),
                
                _buildSubmitButton(),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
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

  Widget _buildDurationPanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GymColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (_durationSeconds > 0) ? GymColors.primary.withOpacity(0.1) : Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.timer_rounded,
              color: (_durationSeconds > 0) ? GymColors.primary : GymColors.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              _isAnalyzing
                  ? 'ANALYZING...'
                  : _durationSeconds > 0
                      ? '${(_durationSeconds / 60).floor()} MINUTES ${_durationSeconds % 60} SECONDS'
                      : 'WAITING FOR VIDEO...',
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: _durationSeconds > 0 ? GymColors.textPrimary : GymColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        color: GymColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _category,
          dropdownColor: GymColors.surface,
          isExpanded: true,
          style: GoogleFonts.inter(color: GymColors.textPrimary, fontWeight: FontWeight.w600),
          items: _categories
              .map((c) => DropdownMenuItem(
                    value: c,
                    child: Text(c.toUpperCase(), style: const TextStyle(fontSize: 13, letterSpacing: 0.5)),
                  ))
              .toList(),
          onChanged: (val) {
            if (val != null) setState(() => _category = val);
          },
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 64,
      child: ElevatedButton(
        onPressed: _isUploading ? null : _submit,
        child: _isUploading
            ? const CircularProgressIndicator(color: GymColors.background)
            : Text('PUBLISH CONTENT', style: GoogleFonts.outfit(fontWeight: FontWeight.w900, letterSpacing: 0.5)),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {int maxLines = 1, String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: GymColors.textSecondary,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.inter(
              color: GymColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: GymColors.textSecondary.withOpacity(0.3)),
            contentPadding: const EdgeInsets.all(20),
          ),
          validator: (val) => val == null || val.isEmpty ? 'Required' : null,
        ),
      ],
    );
  }
}

class _FilePickerCard extends StatelessWidget {
  final String label;
  final String? fileName;
  final IconData icon;
  final VoidCallback onTap;

  const _FilePickerCard({
    required this.label,
    required this.fileName,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSelected = fileName != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 120,
        decoration: BoxDecoration(
          color: isSelected ? GymColors.primary.withOpacity(0.05) : GymColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? GymColors.primary : Colors.white.withOpacity(0.05),
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? GymColors.primary : GymColors.textSecondary, size: 32),
            const SizedBox(height: 12),
            Text(
              isSelected ? 'SELECTED' : label,
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: isSelected ? GymColors.primary : GymColors.textSecondary,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
