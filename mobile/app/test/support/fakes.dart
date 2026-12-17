import 'dart:async';

import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_riverpod/misc.dart';
import 'package:latlong2/latlong.dart';
import 'package:gaarsi/core/l10n/locale_controller.dart';
import 'package:gaarsi/core/map/gaarsi_map.dart';
import 'package:gaarsi/features/auth/data/auth_repository.dart';
import 'package:gaarsi/features/auth/data/token_store.dart';
import 'package:gaarsi/features/auth/domain/auth_models.dart';
import 'package:gaarsi/features/deliveries/data/deliveries_repository.dart';
import 'package:gaarsi/features/deliveries/domain/delivery.dart';
import 'package:gaarsi/features/driver/data/driver_repository.dart';
import 'package:gaarsi/features/driver/domain/driver_profile.dart';
import 'package:gaarsi/core/design/widgets/status_pill.dart';
import 'package:gaarsi/features/health/data/health_repository.dart';
import 'package:gaarsi/features/history/data/history_repository.dart';
import 'package:gaarsi/features/new_delivery/data/new_delivery_repository.dart';
import 'package:gaarsi/features/new_delivery/domain/delivery_draft.dart';

AppUser customer({bool mustChange = false}) => AppUser(
  id: 'u-customer',
  fullName: 'Amina Customer',
  phone: '+252634000001',
  platformRole: 'CUSTOMER',
  mustChangePassword: mustChange,
);

AppUser driver({
  bool mustChange = false,
  String companyStatus = 'ACTIVE',
  String id = 'u-driver',
}) => AppUser(
  id: id,
  fullName: 'Omar Driver',
  phone: '+252634000002',
  platformRole: 'NONE',
  mustChangePassword: mustChange,
  memberships: [
    Membership(
      companyId: 'c-1',
      companyName: 'Borama Express',
      role: 'DRIVER',
      companyStatus: companyStatus,
    ),
  ],
);

AppUser companyAdmin() => const AppUser(
  id: 'u-admin',
  fullName: 'Hodan Admin',
  phone: '+252634000003',
  platformRole: 'NONE',
  mustChangePassword: false,
  memberships: [
    Membership(
      companyId: 'c-1',
      companyName: 'Borama Express',
      role: 'COMPANY_ADMIN',
      companyStatus: 'ACTIVE',
    ),
  ],
);

AppUser superAdmin() => const AppUser(
  id: 'u-super',
  fullName: 'Platform Admin',
  phone: '+252634000004',
  platformRole: 'SUPER_ADMIN',
  mustChangePassword: false,
);

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.token]);

  String? token;

  @override
  Future<String?> readRefreshToken() async => token;

  @override
  Future<void> writeRefreshToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

/// A backend with one account per phone number. Tokens name the user they belong to.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.accounts, {this.revoked = const {}});

  /// The language sent with the last registration.
  String? registeredLanguage;

  /// phone -> (password, user)
  final Map<String, (String, AppUser)> accounts;
  final Set<String> revoked;
  final List<String> loggedOut = [];

  AppUser _byId(String id) =>
      accounts.values.firstWhere((a) => a.$2.id == id).$2;

  AuthTokens _tokensFor(AppUser u) => AuthTokens(
    accessToken: 'access:${u.id}',
    refreshToken: 'refresh:${u.id}',
  );

  @override
  Future<AuthTokens> login(String phone, String password) async {
    final account = accounts[phone];
    if (account == null || account.$1 != password) {
      throw const ApiException(
        statusCode: 401,
        code: 'INVALID_CREDENTIALS',
        message: 'Phone number or password is incorrect',
      );
    }
    return _tokensFor(account.$2);
  }

  @override
  Future<AuthTokens> register(
    String fullName,
    String phone,
    String password, {
    String? language,
  }) async {
    registeredLanguage = language;
    final user = AppUser(
      id: 'u-new',
      fullName: fullName,
      phone: phone,
      platformRole: 'CUSTOMER',
      mustChangePassword: false,
    );
    accounts[phone] = (password, user);
    return _tokensFor(user);
  }

  @override
  Future<AuthTokens> refresh(String refreshToken) async {
    if (revoked.contains(refreshToken)) {
      throw const ApiException(
        statusCode: 401,
        code: 'UNAUTHENTICATED',
        message: 'Your session has expired. Please log in again.',
      );
    }
    return _tokensFor(_byId(refreshToken.substring('refresh:'.length)));
  }

  @override
  Future<AuthTokens> changePassword(
    String accessToken,
    String currentPassword,
    String newPassword,
  ) async {
    final id = accessToken.substring('access:'.length);
    final entry = accounts.entries.firstWhere((e) => e.value.$2.id == id);
    if (entry.value.$1 != currentPassword) {
      throw const ApiException(
        statusCode: 401,
        code: 'INVALID_CREDENTIALS',
        message: 'Current password is incorrect',
      );
    }
    final u = entry.value.$2;
    accounts[entry.key] = (
      newPassword,
      AppUser(
        id: u.id,
        fullName: u.fullName,
        phone: u.phone,
        platformRole: u.platformRole,
        mustChangePassword: false,
        memberships: u.memberships,
      ),
    );
    return _tokensFor(u);
  }

  @override
  Future<AppUser> me(String accessToken) async =>
      _byId(accessToken.substring('access:'.length));

  @override
  Future<void> logout(String refreshToken) async => loggedOut.add(refreshToken);
}

/// The language choice kept in memory instead of device preferences.
class MemoryLocaleStore implements LocaleStore {
  MemoryLocaleStore([this.saved]);

  String? saved;

  @override
  Future<String?> read() async => saved;

  @override
  Future<void> write(String languageCode) async => saved = languageCode;
}

/// The customer's deliveries without a server. [next] decides what the next request gets:
/// a list, an [ApiException] to throw, or a [Completer] that keeps the request pending.
class FakeDeliveriesRepository implements DeliveriesRepository {
  FakeDeliveriesRepository([this.next = const <Delivery>[]]);

  Object next;
  final List<String> tokens = [];

  @override
  Future<List<Delivery>> mine(String accessToken) async {
    tokens.add(accessToken);
    return switch (next) {
      final List<Delivery> list => list,
      final ApiException e => throw e,
      final Completer<List<Delivery>> c => c.future,
      _ => throw StateError('unexpected $next'),
    };
  }
}

/// The driver endpoints without a server. [nextJobs] works like
/// [FakeDeliveriesRepository.next]; [nextAvailability] is null (save what was asked), an
/// [ApiException] to throw, or a [Completer] that keeps the request pending.
class FakeDriverRepository implements DriverRepository {
  FakeDriverRepository([this.nextJobs = const <Delivery>[]]);

  Object nextJobs;
  Object? nextAvailability;

  /// What GET /driver/me answers: a [DriverProfile], an [ApiException] or a [Completer].
  Object nextProfile = const DriverProfile(
    vehicleType: 'Motorbike',
    plateNumber: 'SL-12345',
  );

  /// What PATCH /driver/me answers: null (save what was sent), an [ApiException] or a
  /// [Completer].
  Object? nextUpdate;
  final List<String> jobTokens = [];
  final List<bool> availabilityRequests = [];
  int profileCalls = 0;
  final List<(String, String?)> vehicleUpdates = [];

  @override
  Future<List<Delivery>> jobs(String accessToken) async {
    jobTokens.add(accessToken);
    return switch (nextJobs) {
      final List<Delivery> list => list,
      final ApiException e => throw e,
      final Completer<List<Delivery>> c => c.future,
      _ => throw StateError('unexpected $nextJobs'),
    };
  }

  @override
  Future<bool> setOnline(String accessToken, bool online) async {
    availabilityRequests.add(online);
    return switch (nextAvailability) {
      null => online,
      final ApiException e => throw e,
      final Completer<bool> c => c.future,
      _ => throw StateError('unexpected $nextAvailability'),
    };
  }

  @override
  Future<DriverProfile> profile(String accessToken) async {
    profileCalls++;
    return switch (nextProfile) {
      final DriverProfile p => p,
      final ApiException e => throw e,
      final Completer<DriverProfile> c => c.future,
      _ => throw StateError('unexpected $nextProfile'),
    };
  }

  @override
  Future<DriverProfile> updateVehicle(
    String accessToken, {
    required String vehicleType,
    String? plateNumber,
  }) async {
    vehicleUpdates.add((vehicleType, plateNumber));
    return switch (nextUpdate) {
      null => DriverProfile(vehicleType: vehicleType, plateNumber: plateNumber),
      final ApiException e => throw e,
      final Completer<DriverProfile> c => c.future,
      _ => throw StateError('unexpected $nextUpdate'),
    };
  }
}

/// Companies and saved places without a server. Each `next...` is a value, an
/// [ApiException] to throw, or a [Completer] that keeps the request pending.
class FakeNewDeliveryRepository implements NewDeliveryRepository {
  FakeNewDeliveryRepository({
    this.nextCompanies = const <AvailableCompany>[
      AvailableCompany(id: 'c-1', name: 'Borama Express', area: 'Hargeisa'),
      AvailableCompany(id: 'c-2', name: 'Berbera Cargo'),
    ],
    this.nextPlaces = const <SavedPlace>[],
  });

  Object nextCompanies;
  Object nextPlaces;

  /// null: save and return the place.
  Object? nextSave;
  int companyCalls = 0;
  final List<(String, LatLng, String?)> saved = [];

  static Future<T> _answer<T>(Object next) async => switch (next) {
    final T value => value,
    final ApiException e => throw e,
    final Completer<T> c => c.future,
    _ => throw StateError('unexpected $next'),
  };

  @override
  Future<List<AvailableCompany>> companies(String accessToken, {LatLng? near}) {
    companyCalls++;
    return _answer<List<AvailableCompany>>(nextCompanies);
  }

  @override
  Future<List<SavedPlace>> places(String accessToken) =>
      _answer<List<SavedPlace>>(nextPlaces);

  @override
  Future<SavedPlace> savePlace(
    String accessToken, {
    required String label,
    required LatLng point,
    String? landmark,
  }) async {
    saved.add((label, point, landmark));
    if (nextSave != null) return _answer<SavedPlace>(nextSave!);
    return SavedPlace(
      id: 'p-${saved.length}',
      label: label,
      point: point,
      landmark: landmark,
    );
  }
}

/// Paginated history without a server: filters [all] by status and search (tracking code,
/// places or recipient) and pages it [pageSize] at a time, with the index as the cursor.
/// [next] answers the next call instead, once: an [ApiException] to throw or a [Completer].
class FakeHistoryRepository implements HistoryRepository {
  FakeHistoryRepository([this.all = const [], this.pageSize = 20]);

  List<Delivery> all;
  final int pageSize;
  Object? next;
  final List<
    ({HistoryRole role, DeliveryStatus? status, String search, String? cursor})
  >
  calls = [];

  @override
  Future<DeliveryPage> page(
    String accessToken,
    HistoryRole role, {
    DeliveryStatus? status,
    String search = '',
    String? cursor,
  }) async {
    calls.add((role: role, status: status, search: search, cursor: cursor));
    final answer = next;
    next = null;
    if (answer is ApiException) throw answer;
    if (answer is Completer<DeliveryPage>) return answer.future;
    final q = search.trim().toLowerCase();
    final matches = [
      for (final d in all)
        if ((status == null || d.status == status) &&
            (q.isEmpty ||
                [
                  d.trackingCode,
                  d.pickupText,
                  d.dropoffText,
                  d.recipientName ?? '',
                ].any((t) => t.toLowerCase().contains(q))))
          d,
    ];
    final start = cursor == null ? 0 : int.parse(cursor);
    final end = (start + pageSize).clamp(0, matches.length);
    return DeliveryPage(
      matches.sublist(start, end),
      end < matches.length ? '$end' : null,
    );
  }
}

Delivery delivery(
  String id,
  String status, {
  String code = 'GA-0001',
  String from = 'Hargeisa, Koodbuur',
  String to = 'Hargeisa, 26 June',
  String? company = 'Borama Express',
  String? recipient,
  DateTime? at,
}) => Delivery.fromJson({
  'id': id,
  'trackingCode': code,
  'status': status,
  'pickupText': from,
  'dropoffText': to,
  'createdAt': (at ?? DateTime.utc(2026, 12, 1)).toIso8601String(),
  'company': ?(company == null ? null : {'name': company}),
  'recipientName': ?recipient,
});

List<Override> appOverrides(
  FakeAuthRepository repo,
  MemoryTokenStore store, {
  MemoryLocaleStore? language,
  FakeDeliveriesRepository? deliveries,
  FakeDriverRepository? driver,
  FakeNewDeliveryRepository? newDelivery,
  FakeHistoryRepository? history,
}) => [
  historyRepositoryProvider.overrideWithValue(
    history ?? FakeHistoryRepository(),
  ),
  newDeliveryRepositoryProvider.overrideWithValue(
    newDelivery ?? FakeNewDeliveryRepository(),
  ),
  tileLayerProvider.overrideWithValue(const SizedBox.expand()),
  driverRepositoryProvider.overrideWithValue(driver ?? FakeDriverRepository()),
  authRepositoryProvider.overrideWithValue(repo),
  deliveriesRepositoryProvider.overrideWithValue(
    deliveries ?? FakeDeliveriesRepository(),
  ),
  tokenStoreProvider.overrideWithValue(store),
  localeStoreProvider.overrideWithValue(language ?? MemoryLocaleStore()),
  apiHealthProvider.overrideWith(
    (ref) async => const HealthStatus(status: 'ok', version: '0.1.0'),
  ),
];
