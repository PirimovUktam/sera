// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'promo_code.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PromoCode {

 String get id; String get code; String get discountType; int get discountValueTiyin; int get minOrderTiyin; int get maxUses; int get usedCount; bool get isActive; String? get expiresAt;// Additive: percentage promo uchun maksimal chegirma chegarasi (TIYINDA).
// null = cheksiz. Server `max_discount_tiyin` bilan mos.
 int? get maxDiscountTiyin;
/// Create a copy of PromoCode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PromoCodeCopyWith<PromoCode> get copyWith => _$PromoCodeCopyWithImpl<PromoCode>(this as PromoCode, _$identity);

  /// Serializes this PromoCode to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PromoCode&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.discountType, discountType) || other.discountType == discountType)&&(identical(other.discountValueTiyin, discountValueTiyin) || other.discountValueTiyin == discountValueTiyin)&&(identical(other.minOrderTiyin, minOrderTiyin) || other.minOrderTiyin == minOrderTiyin)&&(identical(other.maxUses, maxUses) || other.maxUses == maxUses)&&(identical(other.usedCount, usedCount) || other.usedCount == usedCount)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.maxDiscountTiyin, maxDiscountTiyin) || other.maxDiscountTiyin == maxDiscountTiyin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,discountType,discountValueTiyin,minOrderTiyin,maxUses,usedCount,isActive,expiresAt,maxDiscountTiyin);

@override
String toString() {
  return 'PromoCode(id: $id, code: $code, discountType: $discountType, discountValueTiyin: $discountValueTiyin, minOrderTiyin: $minOrderTiyin, maxUses: $maxUses, usedCount: $usedCount, isActive: $isActive, expiresAt: $expiresAt, maxDiscountTiyin: $maxDiscountTiyin)';
}


}

/// @nodoc
abstract mixin class $PromoCodeCopyWith<$Res>  {
  factory $PromoCodeCopyWith(PromoCode value, $Res Function(PromoCode) _then) = _$PromoCodeCopyWithImpl;
@useResult
$Res call({
 String id, String code, String discountType, int discountValueTiyin, int minOrderTiyin, int maxUses, int usedCount, bool isActive, String? expiresAt, int? maxDiscountTiyin
});




}
/// @nodoc
class _$PromoCodeCopyWithImpl<$Res>
    implements $PromoCodeCopyWith<$Res> {
  _$PromoCodeCopyWithImpl(this._self, this._then);

  final PromoCode _self;
  final $Res Function(PromoCode) _then;

/// Create a copy of PromoCode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? discountType = null,Object? discountValueTiyin = null,Object? minOrderTiyin = null,Object? maxUses = null,Object? usedCount = null,Object? isActive = null,Object? expiresAt = freezed,Object? maxDiscountTiyin = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,discountType: null == discountType ? _self.discountType : discountType // ignore: cast_nullable_to_non_nullable
as String,discountValueTiyin: null == discountValueTiyin ? _self.discountValueTiyin : discountValueTiyin // ignore: cast_nullable_to_non_nullable
as int,minOrderTiyin: null == minOrderTiyin ? _self.minOrderTiyin : minOrderTiyin // ignore: cast_nullable_to_non_nullable
as int,maxUses: null == maxUses ? _self.maxUses : maxUses // ignore: cast_nullable_to_non_nullable
as int,usedCount: null == usedCount ? _self.usedCount : usedCount // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,maxDiscountTiyin: freezed == maxDiscountTiyin ? _self.maxDiscountTiyin : maxDiscountTiyin // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PromoCode].
extension PromoCodePatterns on PromoCode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PromoCode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PromoCode() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PromoCode value)  $default,){
final _that = this;
switch (_that) {
case _PromoCode():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PromoCode value)?  $default,){
final _that = this;
switch (_that) {
case _PromoCode() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  String discountType,  int discountValueTiyin,  int minOrderTiyin,  int maxUses,  int usedCount,  bool isActive,  String? expiresAt,  int? maxDiscountTiyin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PromoCode() when $default != null:
return $default(_that.id,_that.code,_that.discountType,_that.discountValueTiyin,_that.minOrderTiyin,_that.maxUses,_that.usedCount,_that.isActive,_that.expiresAt,_that.maxDiscountTiyin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  String discountType,  int discountValueTiyin,  int minOrderTiyin,  int maxUses,  int usedCount,  bool isActive,  String? expiresAt,  int? maxDiscountTiyin)  $default,) {final _that = this;
switch (_that) {
case _PromoCode():
return $default(_that.id,_that.code,_that.discountType,_that.discountValueTiyin,_that.minOrderTiyin,_that.maxUses,_that.usedCount,_that.isActive,_that.expiresAt,_that.maxDiscountTiyin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  String discountType,  int discountValueTiyin,  int minOrderTiyin,  int maxUses,  int usedCount,  bool isActive,  String? expiresAt,  int? maxDiscountTiyin)?  $default,) {final _that = this;
switch (_that) {
case _PromoCode() when $default != null:
return $default(_that.id,_that.code,_that.discountType,_that.discountValueTiyin,_that.minOrderTiyin,_that.maxUses,_that.usedCount,_that.isActive,_that.expiresAt,_that.maxDiscountTiyin);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PromoCode implements PromoCode {
  const _PromoCode({required this.id, required this.code, required this.discountType, required this.discountValueTiyin, required this.minOrderTiyin, required this.maxUses, required this.usedCount, required this.isActive, this.expiresAt, this.maxDiscountTiyin});
  factory _PromoCode.fromJson(Map<String, dynamic> json) => _$PromoCodeFromJson(json);

@override final  String id;
@override final  String code;
@override final  String discountType;
@override final  int discountValueTiyin;
@override final  int minOrderTiyin;
@override final  int maxUses;
@override final  int usedCount;
@override final  bool isActive;
@override final  String? expiresAt;
// Additive: percentage promo uchun maksimal chegirma chegarasi (TIYINDA).
// null = cheksiz. Server `max_discount_tiyin` bilan mos.
@override final  int? maxDiscountTiyin;

/// Create a copy of PromoCode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromoCodeCopyWith<_PromoCode> get copyWith => __$PromoCodeCopyWithImpl<_PromoCode>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PromoCodeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PromoCode&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.discountType, discountType) || other.discountType == discountType)&&(identical(other.discountValueTiyin, discountValueTiyin) || other.discountValueTiyin == discountValueTiyin)&&(identical(other.minOrderTiyin, minOrderTiyin) || other.minOrderTiyin == minOrderTiyin)&&(identical(other.maxUses, maxUses) || other.maxUses == maxUses)&&(identical(other.usedCount, usedCount) || other.usedCount == usedCount)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.maxDiscountTiyin, maxDiscountTiyin) || other.maxDiscountTiyin == maxDiscountTiyin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,discountType,discountValueTiyin,minOrderTiyin,maxUses,usedCount,isActive,expiresAt,maxDiscountTiyin);

@override
String toString() {
  return 'PromoCode(id: $id, code: $code, discountType: $discountType, discountValueTiyin: $discountValueTiyin, minOrderTiyin: $minOrderTiyin, maxUses: $maxUses, usedCount: $usedCount, isActive: $isActive, expiresAt: $expiresAt, maxDiscountTiyin: $maxDiscountTiyin)';
}


}

/// @nodoc
abstract mixin class _$PromoCodeCopyWith<$Res> implements $PromoCodeCopyWith<$Res> {
  factory _$PromoCodeCopyWith(_PromoCode value, $Res Function(_PromoCode) _then) = __$PromoCodeCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String discountType, int discountValueTiyin, int minOrderTiyin, int maxUses, int usedCount, bool isActive, String? expiresAt, int? maxDiscountTiyin
});




}
/// @nodoc
class __$PromoCodeCopyWithImpl<$Res>
    implements _$PromoCodeCopyWith<$Res> {
  __$PromoCodeCopyWithImpl(this._self, this._then);

  final _PromoCode _self;
  final $Res Function(_PromoCode) _then;

/// Create a copy of PromoCode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? discountType = null,Object? discountValueTiyin = null,Object? minOrderTiyin = null,Object? maxUses = null,Object? usedCount = null,Object? isActive = null,Object? expiresAt = freezed,Object? maxDiscountTiyin = freezed,}) {
  return _then(_PromoCode(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,discountType: null == discountType ? _self.discountType : discountType // ignore: cast_nullable_to_non_nullable
as String,discountValueTiyin: null == discountValueTiyin ? _self.discountValueTiyin : discountValueTiyin // ignore: cast_nullable_to_non_nullable
as int,minOrderTiyin: null == minOrderTiyin ? _self.minOrderTiyin : minOrderTiyin // ignore: cast_nullable_to_non_nullable
as int,maxUses: null == maxUses ? _self.maxUses : maxUses // ignore: cast_nullable_to_non_nullable
as int,usedCount: null == usedCount ? _self.usedCount : usedCount // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,maxDiscountTiyin: freezed == maxDiscountTiyin ? _self.maxDiscountTiyin : maxDiscountTiyin // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
