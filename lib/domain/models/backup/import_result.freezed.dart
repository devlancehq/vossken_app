// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'import_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImportResult {

 int get added; int get updated; int get deleted;/// Copies made where both versions of a record were kept.
 int get conflicts;/// The sum of the three reasons below.
 int get skipped; List<String> get skippedIds;/// Damaged in the backup.
 int get skippedUnreadable;/// Damaged in this vault, and left as it is.
 int get skippedDamagedHere;/// Written by a newer version of the app.
 int get skippedUnsupported; int get unchanged;/// This vault has a newer edit.
 int get keptNewer;/// Deleted from this vault after the backup was made. These can be
/// brought back until the next import or lock.
 int get deletedHereItems; int get deletedHereFolders;
/// Create a copy of ImportResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportResultCopyWith<ImportResult> get copyWith => _$ImportResultCopyWithImpl<ImportResult>(this as ImportResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImportResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportResult&&(identical(other.added, _this.added) || other.added == _this.added)&&(identical(other.updated, _this.updated) || other.updated == _this.updated)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.conflicts, _this.conflicts) || other.conflicts == _this.conflicts)&&(identical(other.skipped, _this.skipped) || other.skipped == _this.skipped)&&const DeepCollectionEquality().equals(other.skippedIds, _this.skippedIds)&&(identical(other.skippedUnreadable, _this.skippedUnreadable) || other.skippedUnreadable == _this.skippedUnreadable)&&(identical(other.skippedDamagedHere, _this.skippedDamagedHere) || other.skippedDamagedHere == _this.skippedDamagedHere)&&(identical(other.skippedUnsupported, _this.skippedUnsupported) || other.skippedUnsupported == _this.skippedUnsupported)&&(identical(other.unchanged, _this.unchanged) || other.unchanged == _this.unchanged)&&(identical(other.keptNewer, _this.keptNewer) || other.keptNewer == _this.keptNewer)&&(identical(other.deletedHereItems, _this.deletedHereItems) || other.deletedHereItems == _this.deletedHereItems)&&(identical(other.deletedHereFolders, _this.deletedHereFolders) || other.deletedHereFolders == _this.deletedHereFolders));
}


@override
int get hashCode {
  final _this = this as ImportResult;
  return Object.hash(runtimeType,_this.added,_this.updated,_this.deleted,_this.conflicts,_this.skipped,const DeepCollectionEquality().hash(_this.skippedIds),_this.skippedUnreadable,_this.skippedDamagedHere,_this.skippedUnsupported,_this.unchanged,_this.keptNewer,_this.deletedHereItems,_this.deletedHereFolders);
}

@override
String toString() {
  final _this = this as ImportResult;
  return 'ImportResult(added: ${_this.added}, updated: ${_this.updated}, deleted: ${_this.deleted}, conflicts: ${_this.conflicts}, skipped: ${_this.skipped}, skippedIds: ${_this.skippedIds}, skippedUnreadable: ${_this.skippedUnreadable}, skippedDamagedHere: ${_this.skippedDamagedHere}, skippedUnsupported: ${_this.skippedUnsupported}, unchanged: ${_this.unchanged}, keptNewer: ${_this.keptNewer}, deletedHereItems: ${_this.deletedHereItems}, deletedHereFolders: ${_this.deletedHereFolders})';
}


}

/// @nodoc
abstract mixin class $ImportResultCopyWith<$Res>  {
  factory $ImportResultCopyWith(ImportResult value, $Res Function(ImportResult) _then) = _$ImportResultCopyWithImpl;
@useResult
$Res call({
 int added, int updated, int deleted, int conflicts, int skipped, List<String> skippedIds, int skippedUnreadable, int skippedDamagedHere, int skippedUnsupported, int unchanged, int keptNewer, int deletedHereItems, int deletedHereFolders
});




}
/// @nodoc
class _$ImportResultCopyWithImpl<$Res>
    implements $ImportResultCopyWith<$Res> {
  _$ImportResultCopyWithImpl(this._self, this._then);

  final ImportResult _self;
  final $Res Function(ImportResult) _then;

/// Create a copy of ImportResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? added = null,Object? updated = null,Object? deleted = null,Object? conflicts = null,Object? skipped = null,Object? skippedIds = null,Object? skippedUnreadable = null,Object? skippedDamagedHere = null,Object? skippedUnsupported = null,Object? unchanged = null,Object? keptNewer = null,Object? deletedHereItems = null,Object? deletedHereFolders = null,}) {
  return _then(ImportResult(
added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int,updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,skippedIds: null == skippedIds ? _self.skippedIds : skippedIds // ignore: cast_nullable_to_non_nullable
as List<String>,skippedUnreadable: null == skippedUnreadable ? _self.skippedUnreadable : skippedUnreadable // ignore: cast_nullable_to_non_nullable
as int,skippedDamagedHere: null == skippedDamagedHere ? _self.skippedDamagedHere : skippedDamagedHere // ignore: cast_nullable_to_non_nullable
as int,skippedUnsupported: null == skippedUnsupported ? _self.skippedUnsupported : skippedUnsupported // ignore: cast_nullable_to_non_nullable
as int,unchanged: null == unchanged ? _self.unchanged : unchanged // ignore: cast_nullable_to_non_nullable
as int,keptNewer: null == keptNewer ? _self.keptNewer : keptNewer // ignore: cast_nullable_to_non_nullable
as int,deletedHereItems: null == deletedHereItems ? _self.deletedHereItems : deletedHereItems // ignore: cast_nullable_to_non_nullable
as int,deletedHereFolders: null == deletedHereFolders ? _self.deletedHereFolders : deletedHereFolders // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportResult].
extension ImportResultPatterns on ImportResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportResult value)  $default,){
final _that = this;
switch (_that) {
case _ImportResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportResult value)?  $default,){
final _that = this;
switch (_that) {
case _ImportResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int added,  int updated,  int deleted,  int conflicts,  int skipped,  List<String> skippedIds,  int skippedUnreadable,  int skippedDamagedHere,  int skippedUnsupported,  int unchanged,  int keptNewer,  int deletedHereItems,  int deletedHereFolders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportResult() when $default != null:
return $default(_that.added,_that.updated,_that.deleted,_that.conflicts,_that.skipped,_that.skippedIds,_that.skippedUnreadable,_that.skippedDamagedHere,_that.skippedUnsupported,_that.unchanged,_that.keptNewer,_that.deletedHereItems,_that.deletedHereFolders);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int added,  int updated,  int deleted,  int conflicts,  int skipped,  List<String> skippedIds,  int skippedUnreadable,  int skippedDamagedHere,  int skippedUnsupported,  int unchanged,  int keptNewer,  int deletedHereItems,  int deletedHereFolders)  $default,) {final _that = this;
switch (_that) {
case _ImportResult():
return $default(_that.added,_that.updated,_that.deleted,_that.conflicts,_that.skipped,_that.skippedIds,_that.skippedUnreadable,_that.skippedDamagedHere,_that.skippedUnsupported,_that.unchanged,_that.keptNewer,_that.deletedHereItems,_that.deletedHereFolders);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int added,  int updated,  int deleted,  int conflicts,  int skipped,  List<String> skippedIds,  int skippedUnreadable,  int skippedDamagedHere,  int skippedUnsupported,  int unchanged,  int keptNewer,  int deletedHereItems,  int deletedHereFolders)?  $default,) {final _that = this;
switch (_that) {
case _ImportResult() when $default != null:
return $default(_that.added,_that.updated,_that.deleted,_that.conflicts,_that.skipped,_that.skippedIds,_that.skippedUnreadable,_that.skippedDamagedHere,_that.skippedUnsupported,_that.unchanged,_that.keptNewer,_that.deletedHereItems,_that.deletedHereFolders);case _:
  return null;

}
}

}

/// @nodoc


class _ImportResult extends ImportResult {
  const _ImportResult({required this.added, required this.updated, required this.deleted, required this.conflicts, required this.skipped, required  List<String> skippedIds, this.skippedUnreadable = 0, this.skippedDamagedHere = 0, this.skippedUnsupported = 0, this.unchanged = 0, this.keptNewer = 0, this.deletedHereItems = 0, this.deletedHereFolders = 0}): _skippedIds = skippedIds,super._();
  

@override final  int added;
@override final  int updated;
@override final  int deleted;
/// Copies made where both versions of a record were kept.
@override final  int conflicts;
/// The sum of the three reasons below.
@override final  int skipped;
 final  List<String> _skippedIds;
@override List<String> get skippedIds {
  if (_skippedIds is EqualUnmodifiableListView) return _skippedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skippedIds);
}

/// Damaged in the backup.
@override@JsonKey() final  int skippedUnreadable;
/// Damaged in this vault, and left as it is.
@override@JsonKey() final  int skippedDamagedHere;
/// Written by a newer version of the app.
@override@JsonKey() final  int skippedUnsupported;
@override@JsonKey() final  int unchanged;
/// This vault has a newer edit.
@override@JsonKey() final  int keptNewer;
/// Deleted from this vault after the backup was made. These can be
/// brought back until the next import or lock.
@override@JsonKey() final  int deletedHereItems;
@override@JsonKey() final  int deletedHereFolders;

/// Create a copy of ImportResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportResultCopyWith<_ImportResult> get copyWith => __$ImportResultCopyWithImpl<_ImportResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportResult&&(identical(other.added, added) || other.added == added)&&(identical(other.updated, updated) || other.updated == updated)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.conflicts, conflicts) || other.conflicts == conflicts)&&(identical(other.skipped, skipped) || other.skipped == skipped)&&const DeepCollectionEquality().equals(other.skippedIds, _skippedIds)&&(identical(other.skippedUnreadable, skippedUnreadable) || other.skippedUnreadable == skippedUnreadable)&&(identical(other.skippedDamagedHere, skippedDamagedHere) || other.skippedDamagedHere == skippedDamagedHere)&&(identical(other.skippedUnsupported, skippedUnsupported) || other.skippedUnsupported == skippedUnsupported)&&(identical(other.unchanged, unchanged) || other.unchanged == unchanged)&&(identical(other.keptNewer, keptNewer) || other.keptNewer == keptNewer)&&(identical(other.deletedHereItems, deletedHereItems) || other.deletedHereItems == deletedHereItems)&&(identical(other.deletedHereFolders, deletedHereFolders) || other.deletedHereFolders == deletedHereFolders));
}


@override
int get hashCode {
    return Object.hash(runtimeType,added,updated,deleted,conflicts,skipped,const DeepCollectionEquality().hash(_skippedIds),skippedUnreadable,skippedDamagedHere,skippedUnsupported,unchanged,keptNewer,deletedHereItems,deletedHereFolders);
}

@override
String toString() {
    return 'ImportResult(added: $added, updated: $updated, deleted: $deleted, conflicts: $conflicts, skipped: $skipped, skippedIds: $skippedIds, skippedUnreadable: $skippedUnreadable, skippedDamagedHere: $skippedDamagedHere, skippedUnsupported: $skippedUnsupported, unchanged: $unchanged, keptNewer: $keptNewer, deletedHereItems: $deletedHereItems, deletedHereFolders: $deletedHereFolders)';
}


}

/// @nodoc
abstract mixin class _$ImportResultCopyWith<$Res> implements $ImportResultCopyWith<$Res> {
  factory _$ImportResultCopyWith(_ImportResult value, $Res Function(_ImportResult) _then) = __$ImportResultCopyWithImpl;
@override @useResult
$Res call({
 int added, int updated, int deleted, int conflicts, int skipped, List<String> skippedIds, int skippedUnreadable, int skippedDamagedHere, int skippedUnsupported, int unchanged, int keptNewer, int deletedHereItems, int deletedHereFolders
});




}
/// @nodoc
class __$ImportResultCopyWithImpl<$Res>
    implements _$ImportResultCopyWith<$Res> {
  __$ImportResultCopyWithImpl(this._self, this._then);

  final _ImportResult _self;
  final $Res Function(_ImportResult) _then;

/// Create a copy of ImportResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? added = null,Object? updated = null,Object? deleted = null,Object? conflicts = null,Object? skipped = null,Object? skippedIds = null,Object? skippedUnreadable = null,Object? skippedDamagedHere = null,Object? skippedUnsupported = null,Object? unchanged = null,Object? keptNewer = null,Object? deletedHereItems = null,Object? deletedHereFolders = null,}) {
  return _then(_ImportResult(
added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int,updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,skippedIds: null == skippedIds ? _self._skippedIds : skippedIds // ignore: cast_nullable_to_non_nullable
as List<String>,skippedUnreadable: null == skippedUnreadable ? _self.skippedUnreadable : skippedUnreadable // ignore: cast_nullable_to_non_nullable
as int,skippedDamagedHere: null == skippedDamagedHere ? _self.skippedDamagedHere : skippedDamagedHere // ignore: cast_nullable_to_non_nullable
as int,skippedUnsupported: null == skippedUnsupported ? _self.skippedUnsupported : skippedUnsupported // ignore: cast_nullable_to_non_nullable
as int,unchanged: null == unchanged ? _self.unchanged : unchanged // ignore: cast_nullable_to_non_nullable
as int,keptNewer: null == keptNewer ? _self.keptNewer : keptNewer // ignore: cast_nullable_to_non_nullable
as int,deletedHereItems: null == deletedHereItems ? _self.deletedHereItems : deletedHereItems // ignore: cast_nullable_to_non_nullable
as int,deletedHereFolders: null == deletedHereFolders ? _self.deletedHereFolders : deletedHereFolders // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
