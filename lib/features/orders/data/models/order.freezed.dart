// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Order {

 String get id; String get orderNumber; String get userId; String get userName; String get userPhone; List<CartItem> get items; int get subtotalTiyin; int get deliveryFeeTiyin; int get discountTiyin; int get totalTiyin; OrderStatus get status; Address get address; PaymentMethod get paymentMethod; String? get promoCode; String? get notes; String get createdAt; String? get deliveredAt;
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderCopyWith<Order> get copyWith => _$OrderCopyWithImpl<Order>(this as Order, _$identity);

  /// Serializes this Order to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Order&&(identical(other.id, id) || other.id == id)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.userPhone, userPhone) || other.userPhone == userPhone)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.subtotalTiyin, subtotalTiyin) || other.subtotalTiyin == subtotalTiyin)&&(identical(other.deliveryFeeTiyin, deliveryFeeTiyin) || other.deliveryFeeTiyin == deliveryFeeTiyin)&&(identical(other.discountTiyin, discountTiyin) || other.discountTiyin == discountTiyin)&&(identical(other.totalTiyin, totalTiyin) || other.totalTiyin == totalTiyin)&&(identical(other.status, status) || other.status == status)&&(identical(other.address, address) || other.address == address)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.promoCode, promoCode) || other.promoCode == promoCode)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.deliveredAt, deliveredAt) || other.deliveredAt == deliveredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderNumber,userId,userName,userPhone,const DeepCollectionEquality().hash(items),subtotalTiyin,deliveryFeeTiyin,discountTiyin,totalTiyin,status,address,paymentMethod,promoCode,notes,createdAt,deliveredAt);

@override
String toString() {
  return 'Order(id: $id, orderNumber: $orderNumber, userId: $userId, userName: $userName, userPhone: $userPhone, items: $items, subtotalTiyin: $subtotalTiyin, deliveryFeeTiyin: $deliveryFeeTiyin, discountTiyin: $discountTiyin, totalTiyin: $totalTiyin, status: $status, address: $address, paymentMethod: $paymentMethod, promoCode: $promoCode, notes: $notes, createdAt: $createdAt, deliveredAt: $deliveredAt)';
}


}

/// @nodoc
abstract mixin class $OrderCopyWith<$Res>  {
  factory $OrderCopyWith(Order value, $Res Function(Order) _then) = _$OrderCopyWithImpl;
@useResult
$Res call({
 String id, String orderNumber, String userId, String userName, String userPhone, List<CartItem> items, int subtotalTiyin, int deliveryFeeTiyin, int discountTiyin, int totalTiyin, OrderStatus status, Address address, PaymentMethod paymentMethod, String? promoCode, String? notes, String createdAt, String? deliveredAt
});


$AddressCopyWith<$Res> get address;

}
/// @nodoc
class _$OrderCopyWithImpl<$Res>
    implements $OrderCopyWith<$Res> {
  _$OrderCopyWithImpl(this._self, this._then);

  final Order _self;
  final $Res Function(Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderNumber = null,Object? userId = null,Object? userName = null,Object? userPhone = null,Object? items = null,Object? subtotalTiyin = null,Object? deliveryFeeTiyin = null,Object? discountTiyin = null,Object? totalTiyin = null,Object? status = null,Object? address = null,Object? paymentMethod = null,Object? promoCode = freezed,Object? notes = freezed,Object? createdAt = null,Object? deliveredAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderNumber: null == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,userName: null == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String,userPhone: null == userPhone ? _self.userPhone : userPhone // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CartItem>,subtotalTiyin: null == subtotalTiyin ? _self.subtotalTiyin : subtotalTiyin // ignore: cast_nullable_to_non_nullable
as int,deliveryFeeTiyin: null == deliveryFeeTiyin ? _self.deliveryFeeTiyin : deliveryFeeTiyin // ignore: cast_nullable_to_non_nullable
as int,discountTiyin: null == discountTiyin ? _self.discountTiyin : discountTiyin // ignore: cast_nullable_to_non_nullable
as int,totalTiyin: null == totalTiyin ? _self.totalTiyin : totalTiyin // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as Address,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,promoCode: freezed == promoCode ? _self.promoCode : promoCode // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AddressCopyWith<$Res> get address {
  
  return $AddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}
}


/// Adds pattern-matching-related methods to [Order].
extension OrderPatterns on Order {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Order value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Order value)  $default,){
final _that = this;
switch (_that) {
case _Order():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Order value)?  $default,){
final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String orderNumber,  String userId,  String userName,  String userPhone,  List<CartItem> items,  int subtotalTiyin,  int deliveryFeeTiyin,  int discountTiyin,  int totalTiyin,  OrderStatus status,  Address address,  PaymentMethod paymentMethod,  String? promoCode,  String? notes,  String createdAt,  String? deliveredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.orderNumber,_that.userId,_that.userName,_that.userPhone,_that.items,_that.subtotalTiyin,_that.deliveryFeeTiyin,_that.discountTiyin,_that.totalTiyin,_that.status,_that.address,_that.paymentMethod,_that.promoCode,_that.notes,_that.createdAt,_that.deliveredAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String orderNumber,  String userId,  String userName,  String userPhone,  List<CartItem> items,  int subtotalTiyin,  int deliveryFeeTiyin,  int discountTiyin,  int totalTiyin,  OrderStatus status,  Address address,  PaymentMethod paymentMethod,  String? promoCode,  String? notes,  String createdAt,  String? deliveredAt)  $default,) {final _that = this;
switch (_that) {
case _Order():
return $default(_that.id,_that.orderNumber,_that.userId,_that.userName,_that.userPhone,_that.items,_that.subtotalTiyin,_that.deliveryFeeTiyin,_that.discountTiyin,_that.totalTiyin,_that.status,_that.address,_that.paymentMethod,_that.promoCode,_that.notes,_that.createdAt,_that.deliveredAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String orderNumber,  String userId,  String userName,  String userPhone,  List<CartItem> items,  int subtotalTiyin,  int deliveryFeeTiyin,  int discountTiyin,  int totalTiyin,  OrderStatus status,  Address address,  PaymentMethod paymentMethod,  String? promoCode,  String? notes,  String createdAt,  String? deliveredAt)?  $default,) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.orderNumber,_that.userId,_that.userName,_that.userPhone,_that.items,_that.subtotalTiyin,_that.deliveryFeeTiyin,_that.discountTiyin,_that.totalTiyin,_that.status,_that.address,_that.paymentMethod,_that.promoCode,_that.notes,_that.createdAt,_that.deliveredAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Order implements Order {
  const _Order({required this.id, required this.orderNumber, required this.userId, required this.userName, required this.userPhone, required final  List<CartItem> items, required this.subtotalTiyin, required this.deliveryFeeTiyin, required this.discountTiyin, required this.totalTiyin, required this.status, required this.address, required this.paymentMethod, this.promoCode, this.notes, required this.createdAt, this.deliveredAt}): _items = items;
  factory _Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);

@override final  String id;
@override final  String orderNumber;
@override final  String userId;
@override final  String userName;
@override final  String userPhone;
 final  List<CartItem> _items;
@override List<CartItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int subtotalTiyin;
@override final  int deliveryFeeTiyin;
@override final  int discountTiyin;
@override final  int totalTiyin;
@override final  OrderStatus status;
@override final  Address address;
@override final  PaymentMethod paymentMethod;
@override final  String? promoCode;
@override final  String? notes;
@override final  String createdAt;
@override final  String? deliveredAt;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderCopyWith<_Order> get copyWith => __$OrderCopyWithImpl<_Order>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Order&&(identical(other.id, id) || other.id == id)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.userPhone, userPhone) || other.userPhone == userPhone)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.subtotalTiyin, subtotalTiyin) || other.subtotalTiyin == subtotalTiyin)&&(identical(other.deliveryFeeTiyin, deliveryFeeTiyin) || other.deliveryFeeTiyin == deliveryFeeTiyin)&&(identical(other.discountTiyin, discountTiyin) || other.discountTiyin == discountTiyin)&&(identical(other.totalTiyin, totalTiyin) || other.totalTiyin == totalTiyin)&&(identical(other.status, status) || other.status == status)&&(identical(other.address, address) || other.address == address)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.promoCode, promoCode) || other.promoCode == promoCode)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.deliveredAt, deliveredAt) || other.deliveredAt == deliveredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderNumber,userId,userName,userPhone,const DeepCollectionEquality().hash(_items),subtotalTiyin,deliveryFeeTiyin,discountTiyin,totalTiyin,status,address,paymentMethod,promoCode,notes,createdAt,deliveredAt);

@override
String toString() {
  return 'Order(id: $id, orderNumber: $orderNumber, userId: $userId, userName: $userName, userPhone: $userPhone, items: $items, subtotalTiyin: $subtotalTiyin, deliveryFeeTiyin: $deliveryFeeTiyin, discountTiyin: $discountTiyin, totalTiyin: $totalTiyin, status: $status, address: $address, paymentMethod: $paymentMethod, promoCode: $promoCode, notes: $notes, createdAt: $createdAt, deliveredAt: $deliveredAt)';
}


}

/// @nodoc
abstract mixin class _$OrderCopyWith<$Res> implements $OrderCopyWith<$Res> {
  factory _$OrderCopyWith(_Order value, $Res Function(_Order) _then) = __$OrderCopyWithImpl;
@override @useResult
$Res call({
 String id, String orderNumber, String userId, String userName, String userPhone, List<CartItem> items, int subtotalTiyin, int deliveryFeeTiyin, int discountTiyin, int totalTiyin, OrderStatus status, Address address, PaymentMethod paymentMethod, String? promoCode, String? notes, String createdAt, String? deliveredAt
});


@override $AddressCopyWith<$Res> get address;

}
/// @nodoc
class __$OrderCopyWithImpl<$Res>
    implements _$OrderCopyWith<$Res> {
  __$OrderCopyWithImpl(this._self, this._then);

  final _Order _self;
  final $Res Function(_Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderNumber = null,Object? userId = null,Object? userName = null,Object? userPhone = null,Object? items = null,Object? subtotalTiyin = null,Object? deliveryFeeTiyin = null,Object? discountTiyin = null,Object? totalTiyin = null,Object? status = null,Object? address = null,Object? paymentMethod = null,Object? promoCode = freezed,Object? notes = freezed,Object? createdAt = null,Object? deliveredAt = freezed,}) {
  return _then(_Order(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderNumber: null == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,userName: null == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String,userPhone: null == userPhone ? _self.userPhone : userPhone // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CartItem>,subtotalTiyin: null == subtotalTiyin ? _self.subtotalTiyin : subtotalTiyin // ignore: cast_nullable_to_non_nullable
as int,deliveryFeeTiyin: null == deliveryFeeTiyin ? _self.deliveryFeeTiyin : deliveryFeeTiyin // ignore: cast_nullable_to_non_nullable
as int,discountTiyin: null == discountTiyin ? _self.discountTiyin : discountTiyin // ignore: cast_nullable_to_non_nullable
as int,totalTiyin: null == totalTiyin ? _self.totalTiyin : totalTiyin // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as Address,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,promoCode: freezed == promoCode ? _self.promoCode : promoCode // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AddressCopyWith<$Res> get address {
  
  return $AddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}
}

// dart format on
