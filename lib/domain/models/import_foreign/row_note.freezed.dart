// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'row_note.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RowNote {

 int get row; RowReason get reason;
/// Create a copy of RowNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RowNoteCopyWith<RowNote> get copyWith => _$RowNoteCopyWithImpl<RowNote>(this as RowNote, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RowNote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RowNote&&(identical(other.row, _this.row) || other.row == _this.row)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}


@override
int get hashCode {
  final _this = this as RowNote;
  return Object.hash(runtimeType,_this.row,_this.reason);
}

@override
String toString() {
  final _this = this as RowNote;
  return 'RowNote(row: ${_this.row}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $RowNoteCopyWith<$Res>  {
  factory $RowNoteCopyWith(RowNote value, $Res Function(RowNote) _then) = _$RowNoteCopyWithImpl;
@useResult
$Res call({
 int row, RowReason reason
});




}
/// @nodoc
class _$RowNoteCopyWithImpl<$Res>
    implements $RowNoteCopyWith<$Res> {
  _$RowNoteCopyWithImpl(this._self, this._then);

  final RowNote _self;
  final $Res Function(RowNote) _then;

/// Create a copy of RowNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? row = null,Object? reason = null,}) {
  return _then(RowNote(
row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RowReason,
  ));
}

}


/// Adds pattern-matching-related methods to [RowNote].
extension RowNotePatterns on RowNote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RowNote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RowNote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RowNote value)  $default,){
final _that = this;
switch (_that) {
case _RowNote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RowNote value)?  $default,){
final _that = this;
switch (_that) {
case _RowNote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int row,  RowReason reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RowNote() when $default != null:
return $default(_that.row,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int row,  RowReason reason)  $default,) {final _that = this;
switch (_that) {
case _RowNote():
return $default(_that.row,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int row,  RowReason reason)?  $default,) {final _that = this;
switch (_that) {
case _RowNote() when $default != null:
return $default(_that.row,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _RowNote implements RowNote {
  const _RowNote({required this.row, required this.reason});
  

@override final  int row;
@override final  RowReason reason;

/// Create a copy of RowNote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RowNoteCopyWith<_RowNote> get copyWith => __$RowNoteCopyWithImpl<_RowNote>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RowNote&&(identical(other.row, row) || other.row == row)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,row,reason);
}

@override
String toString() {
    return 'RowNote(row: $row, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$RowNoteCopyWith<$Res> implements $RowNoteCopyWith<$Res> {
  factory _$RowNoteCopyWith(_RowNote value, $Res Function(_RowNote) _then) = __$RowNoteCopyWithImpl;
@override @useResult
$Res call({
 int row, RowReason reason
});




}
/// @nodoc
class __$RowNoteCopyWithImpl<$Res>
    implements _$RowNoteCopyWith<$Res> {
  __$RowNoteCopyWithImpl(this._self, this._then);

  final _RowNote _self;
  final $Res Function(_RowNote) _then;

/// Create a copy of RowNote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? row = null,Object? reason = null,}) {
  return _then(_RowNote(
row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RowReason,
  ));
}


}

// dart format on
