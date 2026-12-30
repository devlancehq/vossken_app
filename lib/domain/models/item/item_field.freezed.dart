// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_field.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ItemField {

 String get id;/// Null for a kind this version doesn't know.
 FieldKind? get kind; String get label; bool get hidden; bool get readOnly;/// Written by a newer version, so it can't be shown.
 bool get unknown; Map<FieldPartName, FieldPart> get parts;/// One safe line for kinds with several parts.
 String? get summary;/// Only for 2FA fields.
 TotpInfo? get totp;/// Only for keys.
 KeyInfo? get key;/// How many words there are. Only for wallet words.
 int? get wordCount;/// When the passkey was made. Only for passkeys.
 DateTime? get passkeyCreatedAt;/// The website may have encrypted data with this passkey. Only for passkeys.
 bool get mayProtectData;/// Only for Android apps: the app's certificate is on record.
 bool get appConfirmed;
/// Create a copy of ItemField
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemFieldCopyWith<ItemField> get copyWith => _$ItemFieldCopyWithImpl<ItemField>(this as ItemField, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ItemField;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemField&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.hidden, _this.hidden) || other.hidden == _this.hidden)&&(identical(other.readOnly, _this.readOnly) || other.readOnly == _this.readOnly)&&(identical(other.unknown, _this.unknown) || other.unknown == _this.unknown)&&const DeepCollectionEquality().equals(other.parts, _this.parts)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.totp, _this.totp) || other.totp == _this.totp)&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.wordCount, _this.wordCount) || other.wordCount == _this.wordCount)&&(identical(other.passkeyCreatedAt, _this.passkeyCreatedAt) || other.passkeyCreatedAt == _this.passkeyCreatedAt)&&(identical(other.mayProtectData, _this.mayProtectData) || other.mayProtectData == _this.mayProtectData)&&(identical(other.appConfirmed, _this.appConfirmed) || other.appConfirmed == _this.appConfirmed));
}


@override
int get hashCode {
  final _this = this as ItemField;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.label,_this.hidden,_this.readOnly,_this.unknown,const DeepCollectionEquality().hash(_this.parts),_this.summary,_this.totp,_this.key,_this.wordCount,_this.passkeyCreatedAt,_this.mayProtectData,_this.appConfirmed);
}



}

/// @nodoc
abstract mixin class $ItemFieldCopyWith<$Res>  {
  factory $ItemFieldCopyWith(ItemField value, $Res Function(ItemField) _then) = _$ItemFieldCopyWithImpl;
@useResult
$Res call({
 String id, FieldKind? kind, String label, bool hidden, bool readOnly, bool unknown, Map<FieldPartName, FieldPart> parts, String? summary, TotpInfo? totp, KeyInfo? key, int? wordCount, DateTime? passkeyCreatedAt, bool mayProtectData, bool appConfirmed
});


$TotpInfoCopyWith<$Res>? get totp;$KeyInfoCopyWith<$Res>? get key;

}
/// @nodoc
class _$ItemFieldCopyWithImpl<$Res>
    implements $ItemFieldCopyWith<$Res> {
  _$ItemFieldCopyWithImpl(this._self, this._then);

  final ItemField _self;
  final $Res Function(ItemField) _then;

/// Create a copy of ItemField
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = freezed,Object? label = null,Object? hidden = null,Object? readOnly = null,Object? unknown = null,Object? parts = null,Object? summary = freezed,Object? totp = freezed,Object? key = freezed,Object? wordCount = freezed,Object? passkeyCreatedAt = freezed,Object? mayProtectData = null,Object? appConfirmed = null,}) {
  return _then(ItemField(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FieldKind?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,readOnly: null == readOnly ? _self.readOnly : readOnly // ignore: cast_nullable_to_non_nullable
as bool,unknown: null == unknown ? _self.unknown : unknown // ignore: cast_nullable_to_non_nullable
as bool,parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as Map<FieldPartName, FieldPart>,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,totp: freezed == totp ? _self.totp : totp // ignore: cast_nullable_to_non_nullable
as TotpInfo?,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as KeyInfo?,wordCount: freezed == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as int?,passkeyCreatedAt: freezed == passkeyCreatedAt ? _self.passkeyCreatedAt : passkeyCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,mayProtectData: null == mayProtectData ? _self.mayProtectData : mayProtectData // ignore: cast_nullable_to_non_nullable
as bool,appConfirmed: null == appConfirmed ? _self.appConfirmed : appConfirmed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ItemField
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TotpInfoCopyWith<$Res>? get totp {
    if (_self.totp == null) {
    return null;
  }

  return $TotpInfoCopyWith<$Res>(_self.totp!, (value) {
    return _then(_self.copyWith(totp: value));
  });
}/// Create a copy of ItemField
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$KeyInfoCopyWith<$Res>? get key {
    if (_self.key == null) {
    return null;
  }

  return $KeyInfoCopyWith<$Res>(_self.key!, (value) {
    return _then(_self.copyWith(key: value));
  });
}
}


/// Adds pattern-matching-related methods to [ItemField].
extension ItemFieldPatterns on ItemField {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemField value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemField() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemField value)  $default,){
final _that = this;
switch (_that) {
case _ItemField():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemField value)?  $default,){
final _that = this;
switch (_that) {
case _ItemField() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  FieldKind? kind,  String label,  bool hidden,  bool readOnly,  bool unknown,  Map<FieldPartName, FieldPart> parts,  String? summary,  TotpInfo? totp,  KeyInfo? key,  int? wordCount,  DateTime? passkeyCreatedAt,  bool mayProtectData,  bool appConfirmed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemField() when $default != null:
return $default(_that.id,_that.kind,_that.label,_that.hidden,_that.readOnly,_that.unknown,_that.parts,_that.summary,_that.totp,_that.key,_that.wordCount,_that.passkeyCreatedAt,_that.mayProtectData,_that.appConfirmed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  FieldKind? kind,  String label,  bool hidden,  bool readOnly,  bool unknown,  Map<FieldPartName, FieldPart> parts,  String? summary,  TotpInfo? totp,  KeyInfo? key,  int? wordCount,  DateTime? passkeyCreatedAt,  bool mayProtectData,  bool appConfirmed)  $default,) {final _that = this;
switch (_that) {
case _ItemField():
return $default(_that.id,_that.kind,_that.label,_that.hidden,_that.readOnly,_that.unknown,_that.parts,_that.summary,_that.totp,_that.key,_that.wordCount,_that.passkeyCreatedAt,_that.mayProtectData,_that.appConfirmed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  FieldKind? kind,  String label,  bool hidden,  bool readOnly,  bool unknown,  Map<FieldPartName, FieldPart> parts,  String? summary,  TotpInfo? totp,  KeyInfo? key,  int? wordCount,  DateTime? passkeyCreatedAt,  bool mayProtectData,  bool appConfirmed)?  $default,) {final _that = this;
switch (_that) {
case _ItemField() when $default != null:
return $default(_that.id,_that.kind,_that.label,_that.hidden,_that.readOnly,_that.unknown,_that.parts,_that.summary,_that.totp,_that.key,_that.wordCount,_that.passkeyCreatedAt,_that.mayProtectData,_that.appConfirmed);case _:
  return null;

}
}

}

/// @nodoc


class _ItemField extends ItemField {
  const _ItemField({required this.id, required this.kind, required this.label, required this.hidden, required this.readOnly, required this.unknown, required  Map<FieldPartName, FieldPart> parts, this.summary, this.totp, this.key, this.wordCount, this.passkeyCreatedAt, this.mayProtectData = false, this.appConfirmed = false}): _parts = parts,super._();
  

@override final  String id;
/// Null for a kind this version doesn't know.
@override final  FieldKind? kind;
@override final  String label;
@override final  bool hidden;
@override final  bool readOnly;
/// Written by a newer version, so it can't be shown.
@override final  bool unknown;
 final  Map<FieldPartName, FieldPart> _parts;
@override Map<FieldPartName, FieldPart> get parts {
  if (_parts is EqualUnmodifiableMapView) return _parts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_parts);
}

/// One safe line for kinds with several parts.
@override final  String? summary;
/// Only for 2FA fields.
@override final  TotpInfo? totp;
/// Only for keys.
@override final  KeyInfo? key;
/// How many words there are. Only for wallet words.
@override final  int? wordCount;
/// When the passkey was made. Only for passkeys.
@override final  DateTime? passkeyCreatedAt;
/// The website may have encrypted data with this passkey. Only for passkeys.
@override@JsonKey() final  bool mayProtectData;
/// Only for Android apps: the app's certificate is on record.
@override@JsonKey() final  bool appConfirmed;

/// Create a copy of ItemField
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemFieldCopyWith<_ItemField> get copyWith => __$ItemFieldCopyWithImpl<_ItemField>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemField&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.label, label) || other.label == label)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.readOnly, readOnly) || other.readOnly == readOnly)&&(identical(other.unknown, unknown) || other.unknown == unknown)&&const DeepCollectionEquality().equals(other.parts, _parts)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.totp, totp) || other.totp == totp)&&(identical(other.key, key) || other.key == key)&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount)&&(identical(other.passkeyCreatedAt, passkeyCreatedAt) || other.passkeyCreatedAt == passkeyCreatedAt)&&(identical(other.mayProtectData, mayProtectData) || other.mayProtectData == mayProtectData)&&(identical(other.appConfirmed, appConfirmed) || other.appConfirmed == appConfirmed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,label,hidden,readOnly,unknown,const DeepCollectionEquality().hash(_parts),summary,totp,key,wordCount,passkeyCreatedAt,mayProtectData,appConfirmed);
}



}

/// @nodoc
abstract mixin class _$ItemFieldCopyWith<$Res> implements $ItemFieldCopyWith<$Res> {
  factory _$ItemFieldCopyWith(_ItemField value, $Res Function(_ItemField) _then) = __$ItemFieldCopyWithImpl;
@override @useResult
$Res call({
 String id, FieldKind? kind, String label, bool hidden, bool readOnly, bool unknown, Map<FieldPartName, FieldPart> parts, String? summary, TotpInfo? totp, KeyInfo? key, int? wordCount, DateTime? passkeyCreatedAt, bool mayProtectData, bool appConfirmed
});


@override $TotpInfoCopyWith<$Res>? get totp;@override $KeyInfoCopyWith<$Res>? get key;

}
/// @nodoc
class __$ItemFieldCopyWithImpl<$Res>
    implements _$ItemFieldCopyWith<$Res> {
  __$ItemFieldCopyWithImpl(this._self, this._then);

  final _ItemField _self;
  final $Res Function(_ItemField) _then;

/// Create a copy of ItemField
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = freezed,Object? label = null,Object? hidden = null,Object? readOnly = null,Object? unknown = null,Object? parts = null,Object? summary = freezed,Object? totp = freezed,Object? key = freezed,Object? wordCount = freezed,Object? passkeyCreatedAt = freezed,Object? mayProtectData = null,Object? appConfirmed = null,}) {
  return _then(_ItemField(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FieldKind?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,readOnly: null == readOnly ? _self.readOnly : readOnly // ignore: cast_nullable_to_non_nullable
as bool,unknown: null == unknown ? _self.unknown : unknown // ignore: cast_nullable_to_non_nullable
as bool,parts: null == parts ? _self._parts : parts // ignore: cast_nullable_to_non_nullable
as Map<FieldPartName, FieldPart>,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,totp: freezed == totp ? _self.totp : totp // ignore: cast_nullable_to_non_nullable
as TotpInfo?,key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as KeyInfo?,wordCount: freezed == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as int?,passkeyCreatedAt: freezed == passkeyCreatedAt ? _self.passkeyCreatedAt : passkeyCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,mayProtectData: null == mayProtectData ? _self.mayProtectData : mayProtectData // ignore: cast_nullable_to_non_nullable
as bool,appConfirmed: null == appConfirmed ? _self.appConfirmed : appConfirmed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ItemField
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TotpInfoCopyWith<$Res>? get totp {
    if (_self.totp == null) {
    return null;
  }

  return $TotpInfoCopyWith<$Res>(_self.totp!, (value) {
    return _then(_self.copyWith(totp: value));
  });
}/// Create a copy of ItemField
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$KeyInfoCopyWith<$Res>? get key {
    if (_self.key == null) {
    return null;
  }

  return $KeyInfoCopyWith<$Res>(_self.key!, (value) {
    return _then(_self.copyWith(key: value));
  });
}
}

// dart format on
