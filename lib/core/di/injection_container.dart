import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

// Auth feature
import '../../features/auth/data/datasources/firebase_auth_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_up.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

// Subscription feature
import '../../features/subscription/data/datasources/subscription_datasource.dart';
import '../../features/subscription/data/repositories/subscription_repository_impl.dart';
import '../../features/subscription/domain/repositories/subscription_repository.dart';
import '../../features/subscription/domain/usecases/check_access.dart';

// Admin feature
import '../../features/admin/data/datasources/admin_datasource.dart';
import '../../features/admin/data/repositories/admin_repository_impl.dart';
import '../../features/admin/domain/repositories/admin_repository.dart';
import '../../features/admin/domain/usecases/activate_user.dart';
import '../../features/admin/domain/usecases/get_all_users.dart';
import '../../features/admin/domain/usecases/update_subscription.dart';
import '../../features/admin/domain/usecases/upload_video.dart';
import '../../features/admin/presentation/bloc/admin_bloc.dart';

import '../../features/vod_library/data/datasources/vod_datasource.dart';
import '../../features/vod_library/data/repositories/vod_repository_impl.dart';
import '../../features/vod_library/domain/repositories/vod_repository.dart';
import '../../features/vod_library/domain/usecases/stream_videos.dart';
import '../../features/vod_library/domain/usecases/get_video_by_id.dart';
import '../../features/vod_library/presentation/bloc/vod_bloc.dart';
import '../../features/qr_entry/data/datasources/qr_entry_datasource.dart';
import '../../features/qr_entry/data/repositories/qr_entry_repository_impl.dart';
import '../../features/qr_entry/domain/repositories/qr_entry_repository.dart';
import '../../features/qr_entry/domain/usecases/get_qr_token.dart';
import '../../features/qr_entry/presentation/bloc/qr_entry_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ── External ──────────────────────────────────────
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseFunctions.instance);

  // ── Auth Feature ──────────────────────────────────
  // Data
  sl.registerLazySingleton<FirebaseAuthDatasource>(
    () => FirebaseAuthDatasourceImpl(
      firebaseAuth: sl(),
      firestore: sl(),
    ),
  );
  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(datasource: sl()),
  );
  // Use cases
  sl.registerLazySingleton(() => SignIn(sl()));
  sl.registerLazySingleton(() => SignUp(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  // BLoC
  sl.registerFactory(
    () => AuthBloc(
      signIn: sl(),
      signUp: sl(),
      signOut: sl(),
      getCurrentUser: sl(),
    ),
  );

  // ── Subscription Feature ──────────────────────────
  sl.registerLazySingleton<SubscriptionDatasource>(
    () => SubscriptionDatasourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(datasource: sl()),
  );
  sl.registerLazySingleton(() => CheckAccess(sl()));

  // ── Admin Feature ─────────────────────────────────
  sl.registerLazySingleton<AdminDatasource>(
    () => AdminDatasourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<AdminRepository>(
    () => AdminRepositoryImpl(datasource: sl()),
  );
  sl.registerLazySingleton(() => ActivateUser(sl()));
  sl.registerLazySingleton(() => GetAllUsers(sl()));
  sl.registerLazySingleton(() => UpdateSubscription(sl()));
  sl.registerLazySingleton(() => UploadVideo(sl()));
  sl.registerFactory(
    () => AdminBloc(
      activateUser: sl(),
      getAllUsers: sl(),
      updateSubscription: sl(),
      uploadVideo: sl(),
    ),
  );

  // ── QR Entry Feature ──────────────────────────────
  sl.registerLazySingleton<QrEntryDatasource>(
    () => QrEntryDatasourceImpl(functions: sl()),
  );
  sl.registerLazySingleton<QrEntryRepository>(
    () => QrEntryRepositoryImpl(datasource: sl()),
  );
  sl.registerLazySingleton(() => GetQrToken(sl()));
  sl.registerFactory(() => QrEntryBloc(getQrToken: sl()));

  // ── VOD Library Feature ───────────────────────────
  sl.registerLazySingleton<VodDatasource>(
    () => VodDatasourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<VodRepository>(
    () => VodRepositoryImpl(datasource: sl()),
  );
  sl.registerLazySingleton(() => StreamVideos(sl()));
  sl.registerLazySingleton(() => GetVideoById(sl()));
  sl.registerFactory(() => VodBloc(streamVideos: sl()));
}
