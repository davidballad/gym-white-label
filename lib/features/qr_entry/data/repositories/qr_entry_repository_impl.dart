import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/qr_entry_repository.dart';
import '../datasources/qr_entry_datasource.dart';

class QrEntryRepositoryImpl implements QrEntryRepository {
  final QrEntryDatasource datasource;

  QrEntryRepositoryImpl({required this.datasource});

  @override
  Future<Either<Failure, String>> getQrToken() async {
    try {
      final token = await datasource.getQrToken();
      return Right(token);
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }
}
