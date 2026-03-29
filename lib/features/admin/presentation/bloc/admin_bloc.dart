import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/admin_user_entity.dart';
import '../../domain/usecases/activate_user.dart';
import '../../domain/usecases/get_all_users.dart';
import '../../domain/usecases/update_subscription.dart';
import '../../domain/usecases/upload_video.dart';

// ── Events ──────────────────────────────────────────

abstract class AdminEvent extends Equatable {
  const AdminEvent();
  @override
  List<Object?> get props => [];
}

class LoadUsersRequested extends AdminEvent {
  const LoadUsersRequested();
}

class UpdateUserStatusRequested extends AdminEvent {
  final String uid;
  final String status;
  const UpdateUserStatusRequested({required this.uid, required this.status});
  @override
  List<Object?> get props => [uid, status];
}

class UpdateUserSubscriptionRequested extends AdminEvent {
  final String uid;
  final String type;
  const UpdateUserSubscriptionRequested({required this.uid, required this.type});
  @override
  List<Object?> get props => [uid, type];
}

class UploadVideoRequested extends AdminEvent {
  final String title;
  final String description;
  final String category;
  final String instructorName;
  final int durationSeconds;
  final Uint8List videoBytes;
  final String videoFileName;
  final Uint8List? thumbBytes;

  const UploadVideoRequested({
    required this.title,
    required this.description,
    required this.category,
    required this.instructorName,
    required this.durationSeconds,
    required this.videoBytes,
    required this.videoFileName,
    this.thumbBytes,
  });

  @override
  List<Object?> get props => [title, category, videoFileName];
}

// ── States ──────────────────────────────────────────

abstract class AdminState extends Equatable {
  const AdminState();
  @override
  List<Object?> get props => [];
}

class AdminInitial extends AdminState {
  const AdminInitial();
}

class AdminLoading extends AdminState {
  const AdminLoading();
}

class AdminUsersLoaded extends AdminState {
  final List<AdminUserEntity> users;
  const AdminUsersLoaded(this.users);
  @override
  List<Object?> get props => [users];
}

class AdminActionSuccess extends AdminState {
  final String message;
  const AdminActionSuccess(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminVideoUploadSuccess extends AdminActionSuccess {
  const AdminVideoUploadSuccess() : super('Video uploaded successfully!');
}

class AdminError extends AdminState {
  final String message;
  const AdminError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── BLoC ────────────────────────────────────────────

class AdminBloc extends Bloc<AdminEvent, AdminState> {
  final ActivateUser activateUser;
  final GetAllUsers getAllUsers;
  final UpdateSubscription updateSubscription;
  final UploadVideo uploadVideo;

  AdminBloc({
    required this.activateUser,
    required this.getAllUsers,
    required this.updateSubscription,
    required this.uploadVideo,
  }) : super(const AdminInitial()) {
    on<LoadUsersRequested>(_onLoadUsers);
    on<UpdateUserStatusRequested>(_onUpdateStatus);
    on<UpdateUserSubscriptionRequested>(_onUpdateSubscription);
    on<UploadVideoRequested>(_onUploadVideo);
  }

  Future<void> _onLoadUsers(
      LoadUsersRequested event, Emitter<AdminState> emit) async {
    emit(const AdminLoading());
    await emit.forEach(
      getAllUsers(),
      onData: (users) => AdminUsersLoaded(users),
      onError: (error, _) => AdminError(error.toString()),
    );
  }

  Future<void> _onUpdateStatus(
      UpdateUserStatusRequested event, Emitter<AdminState> emit) async {
    final result = await activateUser(event.uid, event.status);
    result.fold(
      (failure) => emit(AdminError(failure.message)),
      (_) => emit(AdminActionSuccess(
          'User status updated to ${event.status}')),
    );
  }

  Future<void> _onUpdateSubscription(
      UpdateUserSubscriptionRequested event, Emitter<AdminState> emit) async {
    final result = await updateSubscription(event.uid, event.type);
    result.fold(
      (failure) => emit(AdminError(failure.message)),
      (_) => emit(AdminActionSuccess(
          'Subscription updated to ${event.type}')),
    );
  }

  Future<void> _onUploadVideo(
      UploadVideoRequested event, Emitter<AdminState> emit) async {
    emit(const AdminLoading());
    final result = await uploadVideo(
      title: event.title,
      description: event.description,
      category: event.category,
      instructorName: event.instructorName,
      durationSeconds: event.durationSeconds,
      videoBytes: event.videoBytes,
      videoFileName: event.videoFileName,
      thumbBytes: event.thumbBytes,
    );
    result.fold(
      (failure) => emit(AdminError(failure.message)),
      (_) => emit(const AdminVideoUploadSuccess()),
    );
  }
}

