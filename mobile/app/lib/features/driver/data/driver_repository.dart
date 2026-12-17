import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_errors.dart';
import '../../auth/domain/auth_models.dart';
import '../../deliveries/data/deliveries_repository.dart';
import '../../deliveries/domain/delivery.dart';
import '../domain/driver_profile.dart';

/// The driver's endpoints (doc 12, "Driver"). Every method throws [ApiException].
class DriverRepository {
  DriverRepository(this._dio);

  final Dio _dio;

  /// Deliveries assigned to the driver: waiting, active and recently finished.
  Future<List<Delivery>> jobs(String accessToken) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/api/v1/driver/deliveries',
        options: bearer(accessToken),
      );
      return deliveriesFrom(res.data);
    } on DioException catch (e) {
      throw apiExceptionFrom(e);
    }
  }

  /// Goes online or offline; returns the availability the backend saved.
  Future<bool> setOnline(String accessToken, bool online) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        '/api/v1/driver/availability',
        data: {'availability': online ? 'ONLINE' : 'OFFLINE'},
        options: bearer(accessToken),
      );
      final saved = res.data?['availability'];
      if (saved != 'ONLINE' && saved != 'OFFLINE') {
        throw const FormatException('No availability in the response');
      }
      return saved == 'ONLINE';
    } on DioException catch (e) {
      throw apiExceptionFrom(e);
    }
  }

  /// The driver's own record: vehicle type and plate (FR-DRV-02).
  Future<DriverProfile> profile(String accessToken) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/api/v1/driver/me',
        options: bearer(accessToken),
      );
      return DriverProfile.fromResponse(res.data);
    } on DioException catch (e) {
      throw apiExceptionFrom(e);
    }
  }

  /// Saves the vehicle details; an empty plate clears it. Returns what the backend saved.
  Future<DriverProfile> updateVehicle(
    String accessToken, {
    required String vehicleType,
    String? plateNumber,
  }) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        '/api/v1/driver/me',
        data: {'vehicleType': vehicleType, 'plateNumber': plateNumber},
        options: bearer(accessToken),
      );
      return DriverProfile.fromResponse(res.data);
    } on DioException catch (e) {
      throw apiExceptionFrom(e);
    }
  }
}

final driverRepositoryProvider = Provider<DriverRepository>(
  (ref) => DriverRepository(ref.watch(dioProvider)),
);
