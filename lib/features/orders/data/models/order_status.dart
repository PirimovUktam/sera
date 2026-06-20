import 'package:freezed_annotation/freezed_annotation.dart';

/// Buyurtma holati.
/// JSON serializatsiya uchun snake_case bo'lmagani uchun explicit @JsonValue.
enum OrderStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('confirmed')
  confirmed,
  @JsonValue('processing')
  processing,
  @JsonValue('shipped')
  shipped,
  @JsonValue('delivering')
  delivering,
  @JsonValue('delivered')
  delivered,
  @JsonValue('cancelled')
  cancelled,
}
