import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/usecases/get_qr_token.dart';

// ── Events ──────────────────────────────────────────

abstract class QrEntryEvent extends Equatable {
  const QrEntryEvent();
  @override
  List<Object?> get props => [];
}

class FetchQrTokenRequested extends QrEntryEvent {
  const FetchQrTokenRequested();
}

class StartQrAutoRefresh extends QrEntryEvent {
  const StartQrAutoRefresh();
}

// ── States ──────────────────────────────────────────

abstract class QrEntryState extends Equatable {
  const QrEntryState();
  @override
  List<Object?> get props => [];
}

class QrEntryInitial extends QrEntryState {
  const QrEntryInitial();
}

class QrEntryLoading extends QrEntryState {
  const QrEntryLoading();
}

class QrEntryLoaded extends QrEntryState {
  final String token;
  final DateTime expiresAt;
  const QrEntryLoaded({required this.token, required this.expiresAt});
  @override
  List<Object?> get props => [token, expiresAt];
}

class QrEntryError extends QrEntryState {
  final String message;
  const QrEntryError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── BLoC ────────────────────────────────────────────

class QrEntryBloc extends Bloc<QrEntryEvent, QrEntryState> {
  final GetQrToken getQrToken;
  Timer? _refreshTimer;

  QrEntryBloc({required this.getQrToken}) : super(const QrEntryInitial()) {
    on<FetchQrTokenRequested>(_onFetchToken);
    on<StartQrAutoRefresh>(_onStartAutoRefresh);
  }

  Future<void> _onFetchToken(
      FetchQrTokenRequested event, Emitter<QrEntryState> emit) async {
    emit(const QrEntryLoading());
    final result = await getQrToken();
    result.fold(
      (failure) => emit(QrEntryError(failure.message)),
      (token) => emit(QrEntryLoaded(
        token: token,
        expiresAt: DateTime.now().add(const Duration(seconds: 30)),
      )),
    );
  }

  void _onStartAutoRefresh(
      StartQrAutoRefresh event, Emitter<QrEntryState> emit) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 25), (timer) {
      add(const FetchQrTokenRequested());
    });
    // Trigger initial fetch
    add(const FetchQrTokenRequested());
  }

  @override
  Future<void> close() {
    _refreshTimer?.cancel();
    return super.close();
  }
}
