import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_errors.dart';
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
        options: bearer(accessToken),
      );
      return deliveriesFrom(res.data);
    } on DioException catch (e) {
      throw apiExceptionFrom(e);
    }
  }
}

/// The `deliveries` list of a response body.
List<Delivery> deliveriesFrom(Map<String, dynamic>? body) {
  final items = body?['deliveries'];
  if (items is! List) throw const FormatException('No deliveries list');
  return [
    for (final item in items) Delivery.fromJson(item as Map<String, dynamic>),
  ];
}

final deliveriesRepositoryProvider = Provider<DeliveriesRepository>(
  (ref) => DeliveriesRepository(ref.watch(dioProvider)),
);
