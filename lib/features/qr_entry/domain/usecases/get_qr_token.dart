import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/qr_entry_repository.dart';

class GetQrToken {
  final QrEntryRepository repository;

  GetQrToken(this.repository);

  Future<Either<Failure, String>> call() async {
    return await repository.getQrToken();
  }
}
