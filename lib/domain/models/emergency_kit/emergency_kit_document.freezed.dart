// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'emergency_kit_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EmergencyKitDocument {

 String get title; String get created; String get lead; String get secretKeyLabel; String get secretKey; List<String> get notes;
/// Create a copy of EmergencyKitDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmergencyKitDocumentCopyWith<EmergencyKitDocument> get copyWith => _$EmergencyKitDocumentCopyWithImpl<EmergencyKitDocument>(this as EmergencyKitDocument, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EmergencyKitDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmergencyKitDocument&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.created, _this.created) || other.created == _this.created)&&(identical(other.lead, _this.lead) || other.lead == _this.lead)&&(identical(other.secretKeyLabel, _this.secretKeyLabel) || other.secretKeyLabel == _this.secretKeyLabel)&&(identical(other.secretKey, _this.secretKey) || other.secretKey == _this.secretKey)&&const DeepCollectionEquality().equals(other.notes, _this.notes));
}


@override
int get hashCode {
  final _this = this as EmergencyKitDocument;
  return Object.hash(runtimeType,_this.title,_this.created,_this.lead,_this.secretKeyLabel,_this.secretKey,const DeepCollectionEquality().hash(_this.notes));
}



}

/// @nodoc
abstract mixin class $EmergencyKitDocumentCopyWith<$Res>  {
  factory $EmergencyKitDocumentCopyWith(EmergencyKitDocument value, $Res Function(EmergencyKitDocument) _then) = _$EmergencyKitDocumentCopyWithImpl;
@useResult
$Res call({
 String title, String created, String lead, String secretKeyLabel, String secretKey, List<String> notes
});




}
/// @nodoc
class _$EmergencyKitDocumentCopyWithImpl<$Res>
    implements $EmergencyKitDocumentCopyWith<$Res> {
  _$EmergencyKitDocumentCopyWithImpl(this._self, this._then);

  final EmergencyKitDocument _self;
  final $Res Function(EmergencyKitDocument) _then;

/// Create a copy of EmergencyKitDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? created = null,Object? lead = null,Object? secretKeyLabel = null,Object? secretKey = null,Object? notes = null,}) {
  return _then(EmergencyKitDocument(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as String,lead: null == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as String,secretKeyLabel: null == secretKeyLabel ? _self.secretKeyLabel : secretKeyLabel // ignore: cast_nullable_to_non_nullable
as String,secretKey: null == secretKey ? _self.secretKey : secretKey // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [EmergencyKitDocument].
extension EmergencyKitDocumentPatterns on EmergencyKitDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EmergencyKitDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EmergencyKitDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EmergencyKitDocument value)  $default,){
final _that = this;
switch (_that) {
case _EmergencyKitDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EmergencyKitDocument value)?  $default,){
final _that = this;
switch (_that) {
case _EmergencyKitDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String created,  String lead,  String secretKeyLabel,  String secretKey,  List<String> notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EmergencyKitDocument() when $default != null:
return $default(_that.title,_that.created,_that.lead,_that.secretKeyLabel,_that.secretKey,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String created,  String lead,  String secretKeyLabel,  String secretKey,  List<String> notes)  $default,) {final _that = this;
switch (_that) {
case _EmergencyKitDocument():
return $default(_that.title,_that.created,_that.lead,_that.secretKeyLabel,_that.secretKey,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String created,  String lead,  String secretKeyLabel,  String secretKey,  List<String> notes)?  $default,) {final _that = this;
switch (_that) {
case _EmergencyKitDocument() when $default != null:
return $default(_that.title,_that.created,_that.lead,_that.secretKeyLabel,_that.secretKey,_that.notes);case _:
  return null;

}
}

}

/// @nodoc


class _EmergencyKitDocument extends EmergencyKitDocument {
  const _EmergencyKitDocument({required this.title, required this.created, required this.lead, required this.secretKeyLabel, required this.secretKey, required  List<String> notes}): _notes = notes,super._();
  

@override final  String title;
@override final  String created;
@override final  String lead;
@override final  String secretKeyLabel;
@override final  String secretKey;
 final  List<String> _notes;
@override List<String> get notes {
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notes);
}


/// Create a copy of EmergencyKitDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmergencyKitDocumentCopyWith<_EmergencyKitDocument> get copyWith => __$EmergencyKitDocumentCopyWithImpl<_EmergencyKitDocument>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EmergencyKitDocument&&(identical(other.title, title) || other.title == title)&&(identical(other.created, created) || other.created == created)&&(identical(other.lead, lead) || other.lead == lead)&&(identical(other.secretKeyLabel, secretKeyLabel) || other.secretKeyLabel == secretKeyLabel)&&(identical(other.secretKey, secretKey) || other.secretKey == secretKey)&&const DeepCollectionEquality().equals(other.notes, _notes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,created,lead,secretKeyLabel,secretKey,const DeepCollectionEquality().hash(_notes));
}



}

/// @nodoc
abstract mixin class _$EmergencyKitDocumentCopyWith<$Res> implements $EmergencyKitDocumentCopyWith<$Res> {
  factory _$EmergencyKitDocumentCopyWith(_EmergencyKitDocument value, $Res Function(_EmergencyKitDocument) _then) = __$EmergencyKitDocumentCopyWithImpl;
@override @useResult
$Res call({
 String title, String created, String lead, String secretKeyLabel, String secretKey, List<String> notes
});




}
/// @nodoc
class __$EmergencyKitDocumentCopyWithImpl<$Res>
    implements _$EmergencyKitDocumentCopyWith<$Res> {
  __$EmergencyKitDocumentCopyWithImpl(this._self, this._then);

  final _EmergencyKitDocument _self;
  final $Res Function(_EmergencyKitDocument) _then;

/// Create a copy of EmergencyKitDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? created = null,Object? lead = null,Object? secretKeyLabel = null,Object? secretKey = null,Object? notes = null,}) {
  return _then(_EmergencyKitDocument(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as String,lead: null == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as String,secretKeyLabel: null == secretKeyLabel ? _self.secretKeyLabel : secretKeyLabel // ignore: cast_nullable_to_non_nullable
as String,secretKey: null == secretKey ? _self.secretKey : secretKey // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
