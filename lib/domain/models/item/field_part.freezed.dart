// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'field_part.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FieldPart {

 bool get hidden;/// Whether a hidden value can be shown on request.
 bool get revealable; bool get copyable;/// Null while the part is hidden.
 String? get value;/// The part holds no value, hidden or not.
 bool get empty;
/// Create a copy of FieldPart
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FieldPartCopyWith<FieldPart> get copyWith => _$FieldPartCopyWithImpl<FieldPart>(this as FieldPart, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FieldPart;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldPart&&(identical(other.hidden, _this.hidden) || other.hidden == _this.hidden)&&(identical(other.revealable, _this.revealable) || other.revealable == _this.revealable)&&(identical(other.copyable, _this.copyable) || other.copyable == _this.copyable)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.empty, _this.empty) || other.empty == _this.empty));
}


@override
int get hashCode {
  final _this = this as FieldPart;
  return Object.hash(runtimeType,_this.hidden,_this.revealable,_this.copyable,_this.value,_this.empty);
}



}

/// @nodoc
abstract mixin class $FieldPartCopyWith<$Res>  {
  factory $FieldPartCopyWith(FieldPart value, $Res Function(FieldPart) _then) = _$FieldPartCopyWithImpl;
@useResult
$Res call({
 bool hidden, bool revealable, bool copyable, String? value, bool empty
});




}
/// @nodoc
class _$FieldPartCopyWithImpl<$Res>
    implements $FieldPartCopyWith<$Res> {
  _$FieldPartCopyWithImpl(this._self, this._then);

  final FieldPart _self;
  final $Res Function(FieldPart) _then;

/// Create a copy of FieldPart
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hidden = null,Object? revealable = null,Object? copyable = null,Object? value = freezed,Object? empty = null,}) {
  return _then(FieldPart(
hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,revealable: null == revealable ? _self.revealable : revealable // ignore: cast_nullable_to_non_nullable
as bool,copyable: null == copyable ? _self.copyable : copyable // ignore: cast_nullable_to_non_nullable
as bool,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,empty: null == empty ? _self.empty : empty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FieldPart].
extension FieldPartPatterns on FieldPart {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FieldPart value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FieldPart() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FieldPart value)  $default,){
final _that = this;
switch (_that) {
case _FieldPart():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FieldPart value)?  $default,){
final _that = this;
switch (_that) {
case _FieldPart() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool hidden,  bool revealable,  bool copyable,  String? value,  bool empty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FieldPart() when $default != null:
return $default(_that.hidden,_that.revealable,_that.copyable,_that.value,_that.empty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool hidden,  bool revealable,  bool copyable,  String? value,  bool empty)  $default,) {final _that = this;
switch (_that) {
case _FieldPart():
return $default(_that.hidden,_that.revealable,_that.copyable,_that.value,_that.empty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool hidden,  bool revealable,  bool copyable,  String? value,  bool empty)?  $default,) {final _that = this;
switch (_that) {
case _FieldPart() when $default != null:
return $default(_that.hidden,_that.revealable,_that.copyable,_that.value,_that.empty);case _:
  return null;

}
}

}

/// @nodoc


class _FieldPart implements FieldPart {
  const _FieldPart({required this.hidden, required this.revealable, required this.copyable, this.value, this.empty = false});
  

@override final  bool hidden;
/// Whether a hidden value can be shown on request.
@override final  bool revealable;
@override final  bool copyable;
/// Null while the part is hidden.
@override final  String? value;
/// The part holds no value, hidden or not.
@override@JsonKey() final  bool empty;

/// Create a copy of FieldPart
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FieldPartCopyWith<_FieldPart> get copyWith => __$FieldPartCopyWithImpl<_FieldPart>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FieldPart&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.revealable, revealable) || other.revealable == revealable)&&(identical(other.copyable, copyable) || other.copyable == copyable)&&(identical(other.value, value) || other.value == value)&&(identical(other.empty, empty) || other.empty == empty));
}


@override
int get hashCode {
    return Object.hash(runtimeType,hidden,revealable,copyable,value,empty);
}



}

/// @nodoc
abstract mixin class _$FieldPartCopyWith<$Res> implements $FieldPartCopyWith<$Res> {
  factory _$FieldPartCopyWith(_FieldPart value, $Res Function(_FieldPart) _then) = __$FieldPartCopyWithImpl;
@override @useResult
$Res call({
 bool hidden, bool revealable, bool copyable, String? value, bool empty
});




}
/// @nodoc
class __$FieldPartCopyWithImpl<$Res>
    implements _$FieldPartCopyWith<$Res> {
  __$FieldPartCopyWithImpl(this._self, this._then);

  final _FieldPart _self;
  final $Res Function(_FieldPart) _then;

/// Create a copy of FieldPart
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hidden = null,Object? revealable = null,Object? copyable = null,Object? value = freezed,Object? empty = null,}) {
  return _then(_FieldPart(
hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,revealable: null == revealable ? _self.revealable : revealable // ignore: cast_nullable_to_non_nullable
as bool,copyable: null == copyable ? _self.copyable : copyable // ignore: cast_nullable_to_non_nullable
as bool,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,empty: null == empty ? _self.empty : empty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
