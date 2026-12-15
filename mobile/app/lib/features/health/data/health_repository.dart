import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

class HealthStatus {
  const HealthStatus({required this.status, required this.version});

  final String status;
  final String version;

  bool get isOk => status == 'ok';

  factory HealthStatus.fromJson(Map<String, dynamic> json) {
    final status = json['status'];
    final version = json['version'];
    if (status is! String || version is! String) {
      throw const FormatException('Unexpected /health response');
    }
    return HealthStatus(status: status, version: version);
  }
}

/// Reads the backend's GET /health endpoint.
class HealthRepository {
  HealthRepository(this._dio);

  final Dio _dio;

  Future<HealthStatus> fetch() async {
    final res = await _dio.get<Map<String, dynamic>>('/health');
    final data = res.data;
    if (data == null) throw const FormatException('Empty /health response');
    return HealthStatus.fromJson(data);
  }
}

final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) => HealthRepository(ref.watch(dioProvider)),
);

final apiHealthProvider = FutureProvider.autoDispose<HealthStatus>(
  (ref) => ref.watch(healthRepositoryProvider).fetch(),
);
