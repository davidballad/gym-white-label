import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';

abstract class QrEntryRepository {
  Future<Either<Failure, String>> getQrToken();
}
