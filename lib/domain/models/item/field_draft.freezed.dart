// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'field_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FieldDraft {

 FieldKind get kind; String get label; FieldValue get value;/// Null for a new field.
 String? get id;/// Only used by kinds with a hidden switch.
 bool get hidden;
/// Create a copy of FieldDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FieldDraftCopyWith<FieldDraft> get copyWith => _$FieldDraftCopyWithImpl<FieldDraft>(this as FieldDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FieldDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldDraft&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.hidden, _this.hidden) || other.hidden == _this.hidden));
}


@override
int get hashCode {
  final _this = this as FieldDraft;
  return Object.hash(runtimeType,_this.kind,_this.label,_this.value,_this.id,_this.hidden);
}



}

/// @nodoc
abstract mixin class $FieldDraftCopyWith<$Res>  {
  factory $FieldDraftCopyWith(FieldDraft value, $Res Function(FieldDraft) _then) = _$FieldDraftCopyWithImpl;
@useResult
$Res call({
 FieldKind kind, String label, FieldValue value, String? id, bool hidden
});


$FieldValueCopyWith<$Res> get value;

}
/// @nodoc
class _$FieldDraftCopyWithImpl<$Res>
    implements $FieldDraftCopyWith<$Res> {
  _$FieldDraftCopyWithImpl(this._self, this._then);

  final FieldDraft _self;
  final $Res Function(FieldDraft) _then;

/// Create a copy of FieldDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? label = null,Object? value = null,Object? id = freezed,Object? hidden = null,}) {
  return _then(FieldDraft(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FieldKind,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as FieldValue,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of FieldDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldValueCopyWith<$Res> get value {
  
  return $FieldValueCopyWith<$Res>(_self.value, (value) {
    return _then(_self.copyWith(value: value));
  });
}
}


/// Adds pattern-matching-related methods to [FieldDraft].
extension FieldDraftPatterns on FieldDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FieldDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FieldDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FieldDraft value)  $default,){
final _that = this;
switch (_that) {
case _FieldDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FieldDraft value)?  $default,){
final _that = this;
switch (_that) {
case _FieldDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( FieldKind kind,  String label,  FieldValue value,  String? id,  bool hidden)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FieldDraft() when $default != null:
return $default(_that.kind,_that.label,_that.value,_that.id,_that.hidden);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( FieldKind kind,  String label,  FieldValue value,  String? id,  bool hidden)  $default,) {final _that = this;
switch (_that) {
case _FieldDraft():
return $default(_that.kind,_that.label,_that.value,_that.id,_that.hidden);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( FieldKind kind,  String label,  FieldValue value,  String? id,  bool hidden)?  $default,) {final _that = this;
switch (_that) {
case _FieldDraft() when $default != null:
return $default(_that.kind,_that.label,_that.value,_that.id,_that.hidden);case _:
  return null;

}
}

}

/// @nodoc


class _FieldDraft implements FieldDraft {
  const _FieldDraft({required this.kind, required this.label, required this.value, this.id, this.hidden = false});
  

@override final  FieldKind kind;
@override final  String label;
@override final  FieldValue value;
/// Null for a new field.
@override final  String? id;
/// Only used by kinds with a hidden switch.
@override@JsonKey() final  bool hidden;

/// Create a copy of FieldDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FieldDraftCopyWith<_FieldDraft> get copyWith => __$FieldDraftCopyWithImpl<_FieldDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FieldDraft&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value)&&(identical(other.id, id) || other.id == id)&&(identical(other.hidden, hidden) || other.hidden == hidden));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,label,value,id,hidden);
}



}

/// @nodoc
abstract mixin class _$FieldDraftCopyWith<$Res> implements $FieldDraftCopyWith<$Res> {
  factory _$FieldDraftCopyWith(_FieldDraft value, $Res Function(_FieldDraft) _then) = __$FieldDraftCopyWithImpl;
@override @useResult
$Res call({
 FieldKind kind, String label, FieldValue value, String? id, bool hidden
});


@override $FieldValueCopyWith<$Res> get value;

}
/// @nodoc
class __$FieldDraftCopyWithImpl<$Res>
    implements _$FieldDraftCopyWith<$Res> {
  __$FieldDraftCopyWithImpl(this._self, this._then);

  final _FieldDraft _self;
  final $Res Function(_FieldDraft) _then;

/// Create a copy of FieldDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? label = null,Object? value = null,Object? id = freezed,Object? hidden = null,}) {
  return _then(_FieldDraft(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FieldKind,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as FieldValue,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of FieldDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldValueCopyWith<$Res> get value {
  
  return $FieldValueCopyWith<$Res>(_self.value, (value) {
    return _then(_self.copyWith(value: value));
  });
}
}

// dart format on
