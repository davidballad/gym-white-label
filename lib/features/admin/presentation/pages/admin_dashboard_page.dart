import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/gym_colors.dart';
import '../../domain/entities/admin_user_entity.dart';
import '../bloc/admin_bloc.dart';
import 'video_upload_page.dart';

/// Admin Console — premium management interface.
class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GymColors.background,
      appBar: AppBar(
        title: Text('ADMIN CONSOLE',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w900, fontSize: 18)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_to_queue_rounded, color: GymColors.primary),
            onPressed: () {
              final adminBloc = context.read<AdminBloc>();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: adminBloc,
                    child: const VideoUploadPage(),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocConsumer<AdminBloc, AdminState>(
        listener: (context, state) {
          if (state is AdminActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: GymColors.success,
              ),
            );
            context.read<AdminBloc>().add(const LoadUsersRequested());
          }
          if (state is AdminError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: GymColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is AdminLoading) {
            return const Center(
              child: CircularProgressIndicator(color: GymColors.primary),
            );
          }
          if (state is AdminUsersLoaded) {
            if (state.users.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_outline_rounded, size: 64, color: GymColors.surfaceVariant),
                    const SizedBox(height: 16),
                    Text(
                      'No members found',
                      style: GoogleFonts.outfit(color: GymColors.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              itemCount: state.users.length,
              itemBuilder: (context, index) {
                return _UserCard(user: state.users[index]);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final AdminUserEntity user;
  const _UserCard({required this.user});

  Color get _statusColor {
    switch (user.membershipStatus) {
      case 'active':
        return GymColors.success;
      case 'suspended':
        return GymColors.suspended;
      case 'pending':
      default:
        return GymColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: GymColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            HapticFeedback.lightImpact();
            _showManageSheet(context);
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                _buildAvatar(),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName ?? 'Anonymous User',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: GymColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: GymColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SubscriptionBadge(label: user.subscriptionLabel),
                    ],
                  ),
                ),
                _StatusBadge(label: user.statusLabel, color: _statusColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: GymColors.primary.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(color: GymColors.primary.withOpacity(0.2)),
      ),
      child: Center(
        child: Text(
          (user.displayName ?? user.email).substring(0, 1).toUpperCase(),
          style: GoogleFonts.outfit(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: GymColors.primary,
          ),
        ),
      ),
    );
  }

  void _showManageSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: GymColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.fromLTRB(32, 12, 32, MediaQuery.of(context).padding.bottom + 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Container(width: 32, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 32),
              Text(
                'MANAGE MEMBER',
                style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w900, color: GymColors.textSecondary, letterSpacing: 1.5),
              ),
              const SizedBox(height: 8),
              Text(
                (user.displayName ?? user.email).toUpperCase(),
                style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w900, color: GymColors.textPrimary),
              ),
              const SizedBox(height: 48),
              _buildSectionLabel('MEMBERSHIP STATUS'),
              const SizedBox(height: 16),
              Row(
                children: [
                  _StatusChip(
                    label: 'Pending',
                    isSelected: user.membershipStatus == 'pending',
                    color: GymColors.warning,
                    onTap: () {
                      context.read<AdminBloc>().add(UpdateUserStatusRequested(uid: user.uid, status: 'pending'));
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 12),
                  _StatusChip(
                    label: 'Active',
                    isSelected: user.membershipStatus == 'active',
                    color: GymColors.success,
                    onTap: () {
                      context.read<AdminBloc>().add(UpdateUserStatusRequested(uid: user.uid, status: 'active'));
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _StatusChip(
                label: 'Suspended Account',
                isSelected: user.membershipStatus == 'suspended',
                color: GymColors.suspended,
                onTap: () {
                  context.read<AdminBloc>().add(UpdateUserStatusRequested(uid: user.uid, status: 'suspended'));
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 40),
              _buildSectionLabel('ACCESS LEVEL'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _StatusChip(
                    label: 'GYM KEY',
                    isSelected: user.subscriptionType == 'gym_key',
                    color: GymColors.primary,
                    onTap: () {
                      context.read<AdminBloc>().add(UpdateUserSubscriptionRequested(uid: user.uid, type: 'gym_key'));
                      Navigator.pop(context);
                    },
                  ),
                  _StatusChip(
                    label: 'ON-DEMAND',
                    isSelected: user.subscriptionType == 'pilates_plus',
                    color: GymColors.primary,
                    onTap: () {
                      context.read<AdminBloc>().add(UpdateUserSubscriptionRequested(uid: user.uid, type: 'pilates_plus'));
                      Navigator.pop(context);
                    },
                  ),
                  _StatusChip(
                    label: 'FULL ACCESS',
                    isSelected: user.subscriptionType == 'both',
                    color: GymColors.primary,
                    onTap: () {
                      context.read<AdminBloc>().add(UpdateUserSubscriptionRequested(uid: user.uid, type: 'both'));
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(text, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w900, color: GymColors.textSecondary, letterSpacing: 2));
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w900, color: color),
      ),
    );
  }
}

class _SubscriptionBadge extends StatelessWidget {
  final String label;
  const _SubscriptionBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: GymColors.textSecondary),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _StatusChip({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? color : GymColors.surfaceVariant.withOpacity(0.1),
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: isSelected ? color : Colors.white.withOpacity(0.05),
            width: 1.5,
          ),
          boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))] : null,
        ),
        child: Text(
          label.toUpperCase(),
          style: GoogleFonts.outfit(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
            color: isSelected ? GymColors.background : GymColors.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
