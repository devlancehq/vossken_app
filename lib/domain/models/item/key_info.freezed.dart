// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'key_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$KeyInfo {

 KeyEncoding get encoding;/// In bytes, as in the file.
 int get size;
/// Create a copy of KeyInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KeyInfoCopyWith<KeyInfo> get copyWith => _$KeyInfoCopyWithImpl<KeyInfo>(this as KeyInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as KeyInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KeyInfo&&(identical(other.encoding, _this.encoding) || other.encoding == _this.encoding)&&(identical(other.size, _this.size) || other.size == _this.size));
}


@override
int get hashCode {
  final _this = this as KeyInfo;
  return Object.hash(runtimeType,_this.encoding,_this.size);
}

@override
String toString() {
  final _this = this as KeyInfo;
  return 'KeyInfo(encoding: ${_this.encoding}, size: ${_this.size})';
}


}

/// @nodoc
abstract mixin class $KeyInfoCopyWith<$Res>  {
  factory $KeyInfoCopyWith(KeyInfo value, $Res Function(KeyInfo) _then) = _$KeyInfoCopyWithImpl;
@useResult
$Res call({
 KeyEncoding encoding, int size
});




}
/// @nodoc
class _$KeyInfoCopyWithImpl<$Res>
    implements $KeyInfoCopyWith<$Res> {
  _$KeyInfoCopyWithImpl(this._self, this._then);

  final KeyInfo _self;
  final $Res Function(KeyInfo) _then;

/// Create a copy of KeyInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? encoding = null,Object? size = null,}) {
  return _then(KeyInfo(
encoding: null == encoding ? _self.encoding : encoding // ignore: cast_nullable_to_non_nullable
as KeyEncoding,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [KeyInfo].
extension KeyInfoPatterns on KeyInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KeyInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KeyInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KeyInfo value)  $default,){
final _that = this;
switch (_that) {
case _KeyInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KeyInfo value)?  $default,){
final _that = this;
switch (_that) {
case _KeyInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( KeyEncoding encoding,  int size)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _KeyInfo() when $default != null:
return $default(_that.encoding,_that.size);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( KeyEncoding encoding,  int size)  $default,) {final _that = this;
switch (_that) {
case _KeyInfo():
return $default(_that.encoding,_that.size);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( KeyEncoding encoding,  int size)?  $default,) {final _that = this;
switch (_that) {
case _KeyInfo() when $default != null:
return $default(_that.encoding,_that.size);case _:
  return null;

}
}

}

/// @nodoc


class _KeyInfo implements KeyInfo {
  const _KeyInfo({required this.encoding, required this.size});
  

@override final  KeyEncoding encoding;
/// In bytes, as in the file.
@override final  int size;

/// Create a copy of KeyInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KeyInfoCopyWith<_KeyInfo> get copyWith => __$KeyInfoCopyWithImpl<_KeyInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KeyInfo&&(identical(other.encoding, encoding) || other.encoding == encoding)&&(identical(other.size, size) || other.size == size));
}


@override
int get hashCode {
    return Object.hash(runtimeType,encoding,size);
}

@override
String toString() {
    return 'KeyInfo(encoding: $encoding, size: $size)';
}


}

/// @nodoc
abstract mixin class _$KeyInfoCopyWith<$Res> implements $KeyInfoCopyWith<$Res> {
  factory _$KeyInfoCopyWith(_KeyInfo value, $Res Function(_KeyInfo) _then) = __$KeyInfoCopyWithImpl;
@override @useResult
$Res call({
 KeyEncoding encoding, int size
});




}
/// @nodoc
class __$KeyInfoCopyWithImpl<$Res>
    implements _$KeyInfoCopyWith<$Res> {
  __$KeyInfoCopyWithImpl(this._self, this._then);

  final _KeyInfo _self;
  final $Res Function(_KeyInfo) _then;

/// Create a copy of KeyInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? encoding = null,Object? size = null,}) {
  return _then(_KeyInfo(
encoding: null == encoding ? _self.encoding : encoding // ignore: cast_nullable_to_non_nullable
as KeyEncoding,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
