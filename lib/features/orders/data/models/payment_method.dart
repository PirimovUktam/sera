import 'package:freezed_annotation/freezed_annotation.dart';

/// To'lov usuli.
/// Server JSON'da `card_transfer` snake_case sifatida keladi,
/// shuning uchun Dart enum nomi `cardTransfer` (camelCase) lekin JSON value
/// `card_transfer` ga moslashtirilgan.
enum PaymentMethod {
  @JsonValue('cash')
  cash,
  @JsonValue('payme')
  payme,
  @JsonValue('click')
  click,
  @JsonValue('card_transfer')
  cardTransfer,
}
