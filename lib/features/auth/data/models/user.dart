import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/models/address.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required String fullName,
    String? email,
    required String phone,
    String? avatar,
    required List<Address> addresses,
    required bool isAdmin,
    required String createdAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
