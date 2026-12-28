// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'column_choice.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ColumnChoice {

 ColumnKind get kind;/// Only used by [ColumnKind.text].
 bool get hide;
/// Create a copy of ColumnChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ColumnChoiceCopyWith<ColumnChoice> get copyWith => _$ColumnChoiceCopyWithImpl<ColumnChoice>(this as ColumnChoice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ColumnChoice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ColumnChoice&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.hide, _this.hide) || other.hide == _this.hide));
}


@override
int get hashCode {
  final _this = this as ColumnChoice;
  return Object.hash(runtimeType,_this.kind,_this.hide);
}

@override
String toString() {
  final _this = this as ColumnChoice;
  return 'ColumnChoice(kind: ${_this.kind}, hide: ${_this.hide})';
}


}

/// @nodoc
abstract mixin class $ColumnChoiceCopyWith<$Res>  {
  factory $ColumnChoiceCopyWith(ColumnChoice value, $Res Function(ColumnChoice) _then) = _$ColumnChoiceCopyWithImpl;
@useResult
$Res call({
 ColumnKind kind, bool hide
});




}
/// @nodoc
class _$ColumnChoiceCopyWithImpl<$Res>
    implements $ColumnChoiceCopyWith<$Res> {
  _$ColumnChoiceCopyWithImpl(this._self, this._then);

  final ColumnChoice _self;
  final $Res Function(ColumnChoice) _then;

/// Create a copy of ColumnChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? hide = null,}) {
  return _then(ColumnChoice(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ColumnKind,hide: null == hide ? _self.hide : hide // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ColumnChoice].
extension ColumnChoicePatterns on ColumnChoice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ColumnChoice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ColumnChoice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ColumnChoice value)  $default,){
final _that = this;
switch (_that) {
case _ColumnChoice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ColumnChoice value)?  $default,){
final _that = this;
switch (_that) {
case _ColumnChoice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ColumnKind kind,  bool hide)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ColumnChoice() when $default != null:
return $default(_that.kind,_that.hide);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ColumnKind kind,  bool hide)  $default,) {final _that = this;
switch (_that) {
case _ColumnChoice():
return $default(_that.kind,_that.hide);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ColumnKind kind,  bool hide)?  $default,) {final _that = this;
switch (_that) {
case _ColumnChoice() when $default != null:
return $default(_that.kind,_that.hide);case _:
  return null;

}
}

}

/// @nodoc


class _ColumnChoice implements ColumnChoice {
  const _ColumnChoice({required this.kind, this.hide = false});
  

@override final  ColumnKind kind;
/// Only used by [ColumnKind.text].
@override@JsonKey() final  bool hide;

/// Create a copy of ColumnChoice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ColumnChoiceCopyWith<_ColumnChoice> get copyWith => __$ColumnChoiceCopyWithImpl<_ColumnChoice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ColumnChoice&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.hide, hide) || other.hide == hide));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,hide);
}

@override
String toString() {
    return 'ColumnChoice(kind: $kind, hide: $hide)';
}


}

/// @nodoc
abstract mixin class _$ColumnChoiceCopyWith<$Res> implements $ColumnChoiceCopyWith<$Res> {
  factory _$ColumnChoiceCopyWith(_ColumnChoice value, $Res Function(_ColumnChoice) _then) = __$ColumnChoiceCopyWithImpl;
@override @useResult
$Res call({
 ColumnKind kind, bool hide
});




}
/// @nodoc
class __$ColumnChoiceCopyWithImpl<$Res>
    implements _$ColumnChoiceCopyWith<$Res> {
  __$ColumnChoiceCopyWithImpl(this._self, this._then);

  final _ColumnChoice _self;
  final $Res Function(_ColumnChoice) _then;

/// Create a copy of ColumnChoice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? hide = null,}) {
  return _then(_ColumnChoice(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ColumnKind,hide: null == hide ? _self.hide : hide // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
