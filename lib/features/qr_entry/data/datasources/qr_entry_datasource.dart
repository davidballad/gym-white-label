import 'package:cloud_functions/cloud_functions.dart';

abstract class QrEntryDatasource {
  Future<String> getQrToken();
}

class QrEntryDatasourceImpl implements QrEntryDatasource {
  final FirebaseFunctions functions;

  QrEntryDatasourceImpl({required this.functions});

  @override
  Future<String> getQrToken() async {
    try {
      final result = await functions.httpsCallable('generateQrToken').call();
      return result.data['token'] as String;
    } on FirebaseFunctionsException catch (e) {
      throw Exception(e.message ?? 'Failed to generate QR token');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }
}
