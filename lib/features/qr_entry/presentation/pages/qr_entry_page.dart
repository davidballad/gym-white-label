import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/gym_colors.dart';
import '../bloc/qr_entry_bloc.dart';

class QrEntryPage extends StatelessWidget {
  const QrEntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GymColors.background,
      appBar: AppBar(
        title: Text('DIGITAL KEY',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.w900, fontSize: 18)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<QrEntryBloc, QrEntryState>(
        builder: (context, state) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'SCAN TO ENTER',
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: GymColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Position the QR code within the scanner frame\nYour key refreshes every 30 seconds.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: GymColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 64),
                  _buildQrContent(state),
                  const SizedBox(height: 64),
                  _buildSecurityBadge(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSecurityBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: GymColors.surface,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_user_rounded,
              color: GymColors.success, size: 20),
          const SizedBox(width: 12),
          Text(
            'ENCRYPTED ACCESS',
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: GymColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrContent(QrEntryState state) {
    if (state is QrEntryLoading) {
      return const SizedBox(
        height: 280,
        width: 280,
        child: Center(
            child: CircularProgressIndicator(color: GymColors.primary)),
      );
    }
    if (state is QrEntryLoaded) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: GymColors.primary.withOpacity(0.2),
              blurRadius: 60,
              spreadRadius: 5,
            ),
          ],
        ),
        child: QrImageView(
          data: state.token,
          version: QrVersions.auto,
          size: 200.0,
          eyeStyle: const QrEyeStyle(
            eyeShape: QrEyeShape.square,
            color: Colors.black,
          ),
          dataModuleStyle: const QrDataModuleStyle(
            dataModuleShape: QrDataModuleShape.square,
            color: Colors.black,
          ),
        ),
      );
    }
    if (state is QrEntryError) {
      return Column(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: GymColors.error, size: 56),
          const SizedBox(height: 20),
          Text(state.message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: GymColors.textPrimary)),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}
