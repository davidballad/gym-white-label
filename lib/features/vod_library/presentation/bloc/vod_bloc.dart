import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/video_entity.dart';
import '../../domain/usecases/stream_videos.dart';

// ── Events ──────────────────────────────────────────

abstract class VodEvent extends Equatable {
  const VodEvent();
  @override
  List<Object?> get props => [];
}

class LoadVideosRequested extends VodEvent {
  final String category;
  const LoadVideosRequested({this.category = 'All'});
  @override
  List<Object?> get props => [category];
}

// ── States ──────────────────────────────────────────

abstract class VodState extends Equatable {
  const VodState();
  @override
  List<Object?> get props => [];
}

class VodInitial extends VodState {
  const VodInitial();
}

class VodLoading extends VodState {
  const VodLoading();
}

class VodLoaded extends VodState {
  final List<VideoEntity> videos;
  final String selectedCategory;
  const VodLoaded({required this.videos, this.selectedCategory = 'All'});
  @override
  List<Object?> get props => [videos, selectedCategory];
}

class VodError extends VodState {
  final String message;
  const VodError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── BLoC ────────────────────────────────────────────

class VodBloc extends Bloc<VodEvent, VodState> {
  final StreamVideos streamVideos;

  VodBloc({required this.streamVideos}) : super(const VodInitial()) {
    on<LoadVideosRequested>(
      _onLoadVideos,
      transformer: restartable(),
    );
  }

  Future<void> _onLoadVideos(
      LoadVideosRequested event, Emitter<VodState> emit) async {
    emit(const VodLoading());

    await emit.forEach<List<VideoEntity>>(
      streamVideos(category: event.category),
      onData: (videos) => VodLoaded(
        videos: videos,
        selectedCategory: event.category,
      ),
      onError: (error, stackTrace) => VodError(error.toString()),
    );
  }
}
