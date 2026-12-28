// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'not_imported_counts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotImportedCounts {

 int get passkeys; int get attachments; int get identities; int get other;
/// Create a copy of NotImportedCounts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotImportedCountsCopyWith<NotImportedCounts> get copyWith => _$NotImportedCountsCopyWithImpl<NotImportedCounts>(this as NotImportedCounts, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotImportedCounts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotImportedCounts&&(identical(other.passkeys, _this.passkeys) || other.passkeys == _this.passkeys)&&(identical(other.attachments, _this.attachments) || other.attachments == _this.attachments)&&(identical(other.identities, _this.identities) || other.identities == _this.identities)&&(identical(other.other, _this.other) || other.other == _this.other));
}


@override
int get hashCode {
  final _this = this as NotImportedCounts;
  return Object.hash(runtimeType,_this.passkeys,_this.attachments,_this.identities,_this.other);
}

@override
String toString() {
  final _this = this as NotImportedCounts;
  return 'NotImportedCounts(passkeys: ${_this.passkeys}, attachments: ${_this.attachments}, identities: ${_this.identities}, other: ${_this.other})';
}


}

/// @nodoc
abstract mixin class $NotImportedCountsCopyWith<$Res>  {
  factory $NotImportedCountsCopyWith(NotImportedCounts value, $Res Function(NotImportedCounts) _then) = _$NotImportedCountsCopyWithImpl;
@useResult
$Res call({
 int passkeys, int attachments, int identities, int other
});




}
/// @nodoc
class _$NotImportedCountsCopyWithImpl<$Res>
    implements $NotImportedCountsCopyWith<$Res> {
  _$NotImportedCountsCopyWithImpl(this._self, this._then);

  final NotImportedCounts _self;
  final $Res Function(NotImportedCounts) _then;

/// Create a copy of NotImportedCounts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? passkeys = null,Object? attachments = null,Object? identities = null,Object? other = null,}) {
  return _then(NotImportedCounts(
passkeys: null == passkeys ? _self.passkeys : passkeys // ignore: cast_nullable_to_non_nullable
as int,attachments: null == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as int,identities: null == identities ? _self.identities : identities // ignore: cast_nullable_to_non_nullable
as int,other: null == other ? _self.other : other // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [NotImportedCounts].
extension NotImportedCountsPatterns on NotImportedCounts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotImportedCounts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotImportedCounts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotImportedCounts value)  $default,){
final _that = this;
switch (_that) {
case _NotImportedCounts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotImportedCounts value)?  $default,){
final _that = this;
switch (_that) {
case _NotImportedCounts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int passkeys,  int attachments,  int identities,  int other)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotImportedCounts() when $default != null:
return $default(_that.passkeys,_that.attachments,_that.identities,_that.other);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int passkeys,  int attachments,  int identities,  int other)  $default,) {final _that = this;
switch (_that) {
case _NotImportedCounts():
return $default(_that.passkeys,_that.attachments,_that.identities,_that.other);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int passkeys,  int attachments,  int identities,  int other)?  $default,) {final _that = this;
switch (_that) {
case _NotImportedCounts() when $default != null:
return $default(_that.passkeys,_that.attachments,_that.identities,_that.other);case _:
  return null;

}
}

}

/// @nodoc


class _NotImportedCounts extends NotImportedCounts {
  const _NotImportedCounts({this.passkeys = 0, this.attachments = 0, this.identities = 0, this.other = 0}): super._();
  

@override@JsonKey() final  int passkeys;
@override@JsonKey() final  int attachments;
@override@JsonKey() final  int identities;
@override@JsonKey() final  int other;

/// Create a copy of NotImportedCounts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotImportedCountsCopyWith<_NotImportedCounts> get copyWith => __$NotImportedCountsCopyWithImpl<_NotImportedCounts>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotImportedCounts&&(identical(other.passkeys, passkeys) || other.passkeys == passkeys)&&(identical(other.attachments, attachments) || other.attachments == attachments)&&(identical(other.identities, identities) || other.identities == identities)&&(identical(other.other, this.other) || other.other == this.other));
}


@override
int get hashCode {
    return Object.hash(runtimeType,passkeys,attachments,identities,other);
}

@override
String toString() {
    return 'NotImportedCounts(passkeys: $passkeys, attachments: $attachments, identities: $identities, other: $other)';
}


}

/// @nodoc
abstract mixin class _$NotImportedCountsCopyWith<$Res> implements $NotImportedCountsCopyWith<$Res> {
  factory _$NotImportedCountsCopyWith(_NotImportedCounts value, $Res Function(_NotImportedCounts) _then) = __$NotImportedCountsCopyWithImpl;
@override @useResult
$Res call({
 int passkeys, int attachments, int identities, int other
});




}
/// @nodoc
class __$NotImportedCountsCopyWithImpl<$Res>
    implements _$NotImportedCountsCopyWith<$Res> {
  __$NotImportedCountsCopyWithImpl(this._self, this._then);

  final _NotImportedCounts _self;
  final $Res Function(_NotImportedCounts) _then;

/// Create a copy of NotImportedCounts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? passkeys = null,Object? attachments = null,Object? identities = null,Object? other = null,}) {
  return _then(_NotImportedCounts(
passkeys: null == passkeys ? _self.passkeys : passkeys // ignore: cast_nullable_to_non_nullable
as int,attachments: null == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as int,identities: null == identities ? _self.identities : identities // ignore: cast_nullable_to_non_nullable
as int,other: null == other ? _self.other : other // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
