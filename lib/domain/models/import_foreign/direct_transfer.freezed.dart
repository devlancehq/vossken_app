// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'direct_transfer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DirectTransfer {

 bool get isAvailable;/// Such as 18.6. Empty if it isn't known.
 String get systemVersion;
/// Create a copy of DirectTransfer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DirectTransferCopyWith<DirectTransfer> get copyWith => _$DirectTransferCopyWithImpl<DirectTransfer>(this as DirectTransfer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DirectTransfer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DirectTransfer&&(identical(other.isAvailable, _this.isAvailable) || other.isAvailable == _this.isAvailable)&&(identical(other.systemVersion, _this.systemVersion) || other.systemVersion == _this.systemVersion));
}


@override
int get hashCode {
  final _this = this as DirectTransfer;
  return Object.hash(runtimeType,_this.isAvailable,_this.systemVersion);
}

@override
String toString() {
  final _this = this as DirectTransfer;
  return 'DirectTransfer(isAvailable: ${_this.isAvailable}, systemVersion: ${_this.systemVersion})';
}


}

/// @nodoc
abstract mixin class $DirectTransferCopyWith<$Res>  {
  factory $DirectTransferCopyWith(DirectTransfer value, $Res Function(DirectTransfer) _then) = _$DirectTransferCopyWithImpl;
@useResult
$Res call({
 bool isAvailable, String systemVersion
});




}
/// @nodoc
class _$DirectTransferCopyWithImpl<$Res>
    implements $DirectTransferCopyWith<$Res> {
  _$DirectTransferCopyWithImpl(this._self, this._then);

  final DirectTransfer _self;
  final $Res Function(DirectTransfer) _then;

/// Create a copy of DirectTransfer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isAvailable = null,Object? systemVersion = null,}) {
  return _then(DirectTransfer(
isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,systemVersion: null == systemVersion ? _self.systemVersion : systemVersion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DirectTransfer].
extension DirectTransferPatterns on DirectTransfer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DirectTransfer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DirectTransfer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DirectTransfer value)  $default,){
final _that = this;
switch (_that) {
case _DirectTransfer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DirectTransfer value)?  $default,){
final _that = this;
switch (_that) {
case _DirectTransfer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isAvailable,  String systemVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DirectTransfer() when $default != null:
return $default(_that.isAvailable,_that.systemVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isAvailable,  String systemVersion)  $default,) {final _that = this;
switch (_that) {
case _DirectTransfer():
return $default(_that.isAvailable,_that.systemVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isAvailable,  String systemVersion)?  $default,) {final _that = this;
switch (_that) {
case _DirectTransfer() when $default != null:
return $default(_that.isAvailable,_that.systemVersion);case _:
  return null;

}
}

}

/// @nodoc


class _DirectTransfer implements DirectTransfer {
  const _DirectTransfer({this.isAvailable = false, this.systemVersion = ''});
  

@override@JsonKey() final  bool isAvailable;
/// Such as 18.6. Empty if it isn't known.
@override@JsonKey() final  String systemVersion;

/// Create a copy of DirectTransfer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DirectTransferCopyWith<_DirectTransfer> get copyWith => __$DirectTransferCopyWithImpl<_DirectTransfer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DirectTransfer&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable)&&(identical(other.systemVersion, systemVersion) || other.systemVersion == systemVersion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isAvailable,systemVersion);
}

@override
String toString() {
    return 'DirectTransfer(isAvailable: $isAvailable, systemVersion: $systemVersion)';
}


}

/// @nodoc
abstract mixin class _$DirectTransferCopyWith<$Res> implements $DirectTransferCopyWith<$Res> {
  factory _$DirectTransferCopyWith(_DirectTransfer value, $Res Function(_DirectTransfer) _then) = __$DirectTransferCopyWithImpl;
@override @useResult
$Res call({
 bool isAvailable, String systemVersion
});




}
/// @nodoc
class __$DirectTransferCopyWithImpl<$Res>
    implements _$DirectTransferCopyWith<$Res> {
  __$DirectTransferCopyWithImpl(this._self, this._then);

  final _DirectTransfer _self;
  final $Res Function(_DirectTransfer) _then;

/// Create a copy of DirectTransfer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isAvailable = null,Object? systemVersion = null,}) {
  return _then(_DirectTransfer(
isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,systemVersion: null == systemVersion ? _self.systemVersion : systemVersion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
