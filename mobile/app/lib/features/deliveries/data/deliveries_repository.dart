import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/domain/auth_models.dart';
import '../domain/delivery.dart';

/// Reads the signed-in customer's deliveries from the backend.
class DeliveriesRepository {
  DeliveriesRepository(this._dio);

  final Dio _dio;

  /// Throws [ApiException] on a backend or network error.
  Future<List<Delivery>> mine(String accessToken) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/api/v1/deliveries/mine',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      final items = res.data?['deliveries'];
      if (items is! List) throw const FormatException('No deliveries list');
      return [
        for (final item in items)
          Delivery.fromJson(item as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      final body = e.response?.data;
      final error = body is Map<String, dynamic> ? body['error'] : null;
      if (error is Map<String, dynamic>) {
        throw ApiException(
          statusCode: e.response?.statusCode,
          code: error['code'] as String? ?? 'ERROR',
          message: error['message'] as String? ?? 'Something went wrong',
        );
      }
      if (e.response != null) {
        throw ApiException(
          statusCode: e.response?.statusCode,
          code: 'ERROR',
          message: e.message ?? e.type.name,
        );
      }
      throw const ApiException.network();
    }
  }
}

final deliveriesRepositoryProvider = Provider<DeliveriesRepository>(
  (ref) => DeliveriesRepository(ref.watch(dioProvider)),
);
