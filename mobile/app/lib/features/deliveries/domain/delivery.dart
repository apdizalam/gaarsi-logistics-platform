import '../../../core/design/widgets/status_pill.dart';

/// A customer's delivery as `GET /api/v1/deliveries/mine` returns it (doc 12, doc 11 columns).
class Delivery {
  const Delivery({
    required this.id,
    required this.trackingCode,
    required this.status,
    required this.pickupText,
    required this.dropoffText,
    required this.createdAt,
    this.companyName,
    this.recipientName,
    this.feeAmount,
    this.currency,
  });

  factory Delivery.fromJson(Map<String, dynamic> json) => Delivery(
    id: json['id'] as String,
    trackingCode: json['trackingCode'] as String,
    status: DeliveryStatus.fromApi(json['status'] as String),
    pickupText: json['pickupText'] as String? ?? '',
    dropoffText: json['dropoffText'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
    companyName: (json['company'] as Map<String, dynamic>?)?['name'] as String?,
    recipientName: json['recipientName'] as String?,
    feeAmount: json['feeAmount'] == null
        ? null
        : num.parse(json['feeAmount'].toString()),
    currency: json['currency'] as String?,
  );

  final String id;
  final String trackingCode;
  final DeliveryStatus status;
  final String pickupText;
  final String dropoffText;
  final DateTime createdAt;
  final String? companyName;
  final String? recipientName;
  final num? feeAmount;
  final String? currency;

  /// Still moving through the lifecycle: not delivered, failed or cancelled.
  bool get isActive => status.isActive;
}

extension DeliveryStatusPhase on DeliveryStatus {
  bool get isActive => switch (this) {
    DeliveryStatus.delivered ||
    DeliveryStatus.failed ||
    DeliveryStatus.cancelled => false,
    _ => true,
  };
}
