// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'import_counts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImportCounts {

 int get items; int get logins; int get cards; int get notes; int get privateKeys;/// Folders inside the import's own folder.
 int get folders;/// Part of the logins.
 int get passkeys;
/// Create a copy of ImportCounts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportCountsCopyWith<ImportCounts> get copyWith => _$ImportCountsCopyWithImpl<ImportCounts>(this as ImportCounts, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImportCounts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportCounts&&(identical(other.items, _this.items) || other.items == _this.items)&&(identical(other.logins, _this.logins) || other.logins == _this.logins)&&(identical(other.cards, _this.cards) || other.cards == _this.cards)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.privateKeys, _this.privateKeys) || other.privateKeys == _this.privateKeys)&&(identical(other.folders, _this.folders) || other.folders == _this.folders)&&(identical(other.passkeys, _this.passkeys) || other.passkeys == _this.passkeys));
}


@override
int get hashCode {
  final _this = this as ImportCounts;
  return Object.hash(runtimeType,_this.items,_this.logins,_this.cards,_this.notes,_this.privateKeys,_this.folders,_this.passkeys);
}

@override
String toString() {
  final _this = this as ImportCounts;
  return 'ImportCounts(items: ${_this.items}, logins: ${_this.logins}, cards: ${_this.cards}, notes: ${_this.notes}, privateKeys: ${_this.privateKeys}, folders: ${_this.folders}, passkeys: ${_this.passkeys})';
}


}

/// @nodoc
abstract mixin class $ImportCountsCopyWith<$Res>  {
  factory $ImportCountsCopyWith(ImportCounts value, $Res Function(ImportCounts) _then) = _$ImportCountsCopyWithImpl;
@useResult
$Res call({
 int items, int logins, int cards, int notes, int privateKeys, int folders, int passkeys
});




}
/// @nodoc
class _$ImportCountsCopyWithImpl<$Res>
    implements $ImportCountsCopyWith<$Res> {
  _$ImportCountsCopyWithImpl(this._self, this._then);

  final ImportCounts _self;
  final $Res Function(ImportCounts) _then;

/// Create a copy of ImportCounts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? logins = null,Object? cards = null,Object? notes = null,Object? privateKeys = null,Object? folders = null,Object? passkeys = null,}) {
  return _then(ImportCounts(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as int,logins: null == logins ? _self.logins : logins // ignore: cast_nullable_to_non_nullable
as int,cards: null == cards ? _self.cards : cards // ignore: cast_nullable_to_non_nullable
as int,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as int,privateKeys: null == privateKeys ? _self.privateKeys : privateKeys // ignore: cast_nullable_to_non_nullable
as int,folders: null == folders ? _self.folders : folders // ignore: cast_nullable_to_non_nullable
as int,passkeys: null == passkeys ? _self.passkeys : passkeys // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportCounts].
extension ImportCountsPatterns on ImportCounts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportCounts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportCounts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportCounts value)  $default,){
final _that = this;
switch (_that) {
case _ImportCounts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportCounts value)?  $default,){
final _that = this;
switch (_that) {
case _ImportCounts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int items,  int logins,  int cards,  int notes,  int privateKeys,  int folders,  int passkeys)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportCounts() when $default != null:
return $default(_that.items,_that.logins,_that.cards,_that.notes,_that.privateKeys,_that.folders,_that.passkeys);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int items,  int logins,  int cards,  int notes,  int privateKeys,  int folders,  int passkeys)  $default,) {final _that = this;
switch (_that) {
case _ImportCounts():
return $default(_that.items,_that.logins,_that.cards,_that.notes,_that.privateKeys,_that.folders,_that.passkeys);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int items,  int logins,  int cards,  int notes,  int privateKeys,  int folders,  int passkeys)?  $default,) {final _that = this;
switch (_that) {
case _ImportCounts() when $default != null:
return $default(_that.items,_that.logins,_that.cards,_that.notes,_that.privateKeys,_that.folders,_that.passkeys);case _:
  return null;

}
}

}

/// @nodoc


class _ImportCounts implements ImportCounts {
  const _ImportCounts({this.items = 0, this.logins = 0, this.cards = 0, this.notes = 0, this.privateKeys = 0, this.folders = 0, this.passkeys = 0});
  

@override@JsonKey() final  int items;
@override@JsonKey() final  int logins;
@override@JsonKey() final  int cards;
@override@JsonKey() final  int notes;
@override@JsonKey() final  int privateKeys;
/// Folders inside the import's own folder.
@override@JsonKey() final  int folders;
/// Part of the logins.
@override@JsonKey() final  int passkeys;

/// Create a copy of ImportCounts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportCountsCopyWith<_ImportCounts> get copyWith => __$ImportCountsCopyWithImpl<_ImportCounts>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportCounts&&(identical(other.items, items) || other.items == items)&&(identical(other.logins, logins) || other.logins == logins)&&(identical(other.cards, cards) || other.cards == cards)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.privateKeys, privateKeys) || other.privateKeys == privateKeys)&&(identical(other.folders, folders) || other.folders == folders)&&(identical(other.passkeys, passkeys) || other.passkeys == passkeys));
}


@override
int get hashCode {
    return Object.hash(runtimeType,items,logins,cards,notes,privateKeys,folders,passkeys);
}

@override
String toString() {
    return 'ImportCounts(items: $items, logins: $logins, cards: $cards, notes: $notes, privateKeys: $privateKeys, folders: $folders, passkeys: $passkeys)';
}


}

/// @nodoc
abstract mixin class _$ImportCountsCopyWith<$Res> implements $ImportCountsCopyWith<$Res> {
  factory _$ImportCountsCopyWith(_ImportCounts value, $Res Function(_ImportCounts) _then) = __$ImportCountsCopyWithImpl;
@override @useResult
$Res call({
 int items, int logins, int cards, int notes, int privateKeys, int folders, int passkeys
});




}
/// @nodoc
class __$ImportCountsCopyWithImpl<$Res>
    implements _$ImportCountsCopyWith<$Res> {
  __$ImportCountsCopyWithImpl(this._self, this._then);

  final _ImportCounts _self;
  final $Res Function(_ImportCounts) _then;

/// Create a copy of ImportCounts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? logins = null,Object? cards = null,Object? notes = null,Object? privateKeys = null,Object? folders = null,Object? passkeys = null,}) {
  return _then(_ImportCounts(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as int,logins: null == logins ? _self.logins : logins // ignore: cast_nullable_to_non_nullable
as int,cards: null == cards ? _self.cards : cards // ignore: cast_nullable_to_non_nullable
as int,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as int,privateKeys: null == privateKeys ? _self.privateKeys : privateKeys // ignore: cast_nullable_to_non_nullable
as int,folders: null == folders ? _self.folders : folders // ignore: cast_nullable_to_non_nullable
as int,passkeys: null == passkeys ? _self.passkeys : passkeys // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
