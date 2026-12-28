// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncResult {

 int get added; int get updated; int get deleted;/// Copies made where both versions of an item were kept.
 int get conflictCopies; int get editBeatDelete; int get repaired; int get skipped;/// Records from the server that didn't open and were set aside.
 int get quarantined; int get pushed;/// Local edits that still have to be sent.
 int get pending;/// The server had lost history, so everything was sent again.
 bool get serverReset;/// Changes the server kept back.
 int get withheld;/// Records the server sent in an older version. They were not used.
 int get rolledBack;
/// Create a copy of SyncResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncResultCopyWith<SyncResult> get copyWith => _$SyncResultCopyWithImpl<SyncResult>(this as SyncResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncResult&&(identical(other.added, _this.added) || other.added == _this.added)&&(identical(other.updated, _this.updated) || other.updated == _this.updated)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.conflictCopies, _this.conflictCopies) || other.conflictCopies == _this.conflictCopies)&&(identical(other.editBeatDelete, _this.editBeatDelete) || other.editBeatDelete == _this.editBeatDelete)&&(identical(other.repaired, _this.repaired) || other.repaired == _this.repaired)&&(identical(other.skipped, _this.skipped) || other.skipped == _this.skipped)&&(identical(other.quarantined, _this.quarantined) || other.quarantined == _this.quarantined)&&(identical(other.pushed, _this.pushed) || other.pushed == _this.pushed)&&(identical(other.pending, _this.pending) || other.pending == _this.pending)&&(identical(other.serverReset, _this.serverReset) || other.serverReset == _this.serverReset)&&(identical(other.withheld, _this.withheld) || other.withheld == _this.withheld)&&(identical(other.rolledBack, _this.rolledBack) || other.rolledBack == _this.rolledBack));
}


@override
int get hashCode {
  final _this = this as SyncResult;
  return Object.hash(runtimeType,_this.added,_this.updated,_this.deleted,_this.conflictCopies,_this.editBeatDelete,_this.repaired,_this.skipped,_this.quarantined,_this.pushed,_this.pending,_this.serverReset,_this.withheld,_this.rolledBack);
}

@override
String toString() {
  final _this = this as SyncResult;
  return 'SyncResult(added: ${_this.added}, updated: ${_this.updated}, deleted: ${_this.deleted}, conflictCopies: ${_this.conflictCopies}, editBeatDelete: ${_this.editBeatDelete}, repaired: ${_this.repaired}, skipped: ${_this.skipped}, quarantined: ${_this.quarantined}, pushed: ${_this.pushed}, pending: ${_this.pending}, serverReset: ${_this.serverReset}, withheld: ${_this.withheld}, rolledBack: ${_this.rolledBack})';
}


}

/// @nodoc
abstract mixin class $SyncResultCopyWith<$Res>  {
  factory $SyncResultCopyWith(SyncResult value, $Res Function(SyncResult) _then) = _$SyncResultCopyWithImpl;
@useResult
$Res call({
 int added, int updated, int deleted, int conflictCopies, int editBeatDelete, int repaired, int skipped, int quarantined, int pushed, int pending, bool serverReset, int withheld, int rolledBack
});




}
/// @nodoc
class _$SyncResultCopyWithImpl<$Res>
    implements $SyncResultCopyWith<$Res> {
  _$SyncResultCopyWithImpl(this._self, this._then);

  final SyncResult _self;
  final $Res Function(SyncResult) _then;

/// Create a copy of SyncResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? added = null,Object? updated = null,Object? deleted = null,Object? conflictCopies = null,Object? editBeatDelete = null,Object? repaired = null,Object? skipped = null,Object? quarantined = null,Object? pushed = null,Object? pending = null,Object? serverReset = null,Object? withheld = null,Object? rolledBack = null,}) {
  return _then(SyncResult(
added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int,updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as int,conflictCopies: null == conflictCopies ? _self.conflictCopies : conflictCopies // ignore: cast_nullable_to_non_nullable
as int,editBeatDelete: null == editBeatDelete ? _self.editBeatDelete : editBeatDelete // ignore: cast_nullable_to_non_nullable
as int,repaired: null == repaired ? _self.repaired : repaired // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,quarantined: null == quarantined ? _self.quarantined : quarantined // ignore: cast_nullable_to_non_nullable
as int,pushed: null == pushed ? _self.pushed : pushed // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,serverReset: null == serverReset ? _self.serverReset : serverReset // ignore: cast_nullable_to_non_nullable
as bool,withheld: null == withheld ? _self.withheld : withheld // ignore: cast_nullable_to_non_nullable
as int,rolledBack: null == rolledBack ? _self.rolledBack : rolledBack // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncResult].
extension SyncResultPatterns on SyncResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncResult value)  $default,){
final _that = this;
switch (_that) {
case _SyncResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncResult value)?  $default,){
final _that = this;
switch (_that) {
case _SyncResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int added,  int updated,  int deleted,  int conflictCopies,  int editBeatDelete,  int repaired,  int skipped,  int quarantined,  int pushed,  int pending,  bool serverReset,  int withheld,  int rolledBack)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncResult() when $default != null:
return $default(_that.added,_that.updated,_that.deleted,_that.conflictCopies,_that.editBeatDelete,_that.repaired,_that.skipped,_that.quarantined,_that.pushed,_that.pending,_that.serverReset,_that.withheld,_that.rolledBack);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int added,  int updated,  int deleted,  int conflictCopies,  int editBeatDelete,  int repaired,  int skipped,  int quarantined,  int pushed,  int pending,  bool serverReset,  int withheld,  int rolledBack)  $default,) {final _that = this;
switch (_that) {
case _SyncResult():
return $default(_that.added,_that.updated,_that.deleted,_that.conflictCopies,_that.editBeatDelete,_that.repaired,_that.skipped,_that.quarantined,_that.pushed,_that.pending,_that.serverReset,_that.withheld,_that.rolledBack);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int added,  int updated,  int deleted,  int conflictCopies,  int editBeatDelete,  int repaired,  int skipped,  int quarantined,  int pushed,  int pending,  bool serverReset,  int withheld,  int rolledBack)?  $default,) {final _that = this;
switch (_that) {
case _SyncResult() when $default != null:
return $default(_that.added,_that.updated,_that.deleted,_that.conflictCopies,_that.editBeatDelete,_that.repaired,_that.skipped,_that.quarantined,_that.pushed,_that.pending,_that.serverReset,_that.withheld,_that.rolledBack);case _:
  return null;

}
}

}

/// @nodoc


class _SyncResult extends SyncResult {
  const _SyncResult({this.added = 0, this.updated = 0, this.deleted = 0, this.conflictCopies = 0, this.editBeatDelete = 0, this.repaired = 0, this.skipped = 0, this.quarantined = 0, this.pushed = 0, this.pending = 0, this.serverReset = false, this.withheld = 0, this.rolledBack = 0}): super._();
  

@override@JsonKey() final  int added;
@override@JsonKey() final  int updated;
@override@JsonKey() final  int deleted;
/// Copies made where both versions of an item were kept.
@override@JsonKey() final  int conflictCopies;
@override@JsonKey() final  int editBeatDelete;
@override@JsonKey() final  int repaired;
@override@JsonKey() final  int skipped;
/// Records from the server that didn't open and were set aside.
@override@JsonKey() final  int quarantined;
@override@JsonKey() final  int pushed;
/// Local edits that still have to be sent.
@override@JsonKey() final  int pending;
/// The server had lost history, so everything was sent again.
@override@JsonKey() final  bool serverReset;
/// Changes the server kept back.
@override@JsonKey() final  int withheld;
/// Records the server sent in an older version. They were not used.
@override@JsonKey() final  int rolledBack;

/// Create a copy of SyncResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncResultCopyWith<_SyncResult> get copyWith => __$SyncResultCopyWithImpl<_SyncResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncResult&&(identical(other.added, added) || other.added == added)&&(identical(other.updated, updated) || other.updated == updated)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.conflictCopies, conflictCopies) || other.conflictCopies == conflictCopies)&&(identical(other.editBeatDelete, editBeatDelete) || other.editBeatDelete == editBeatDelete)&&(identical(other.repaired, repaired) || other.repaired == repaired)&&(identical(other.skipped, skipped) || other.skipped == skipped)&&(identical(other.quarantined, quarantined) || other.quarantined == quarantined)&&(identical(other.pushed, pushed) || other.pushed == pushed)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.serverReset, serverReset) || other.serverReset == serverReset)&&(identical(other.withheld, withheld) || other.withheld == withheld)&&(identical(other.rolledBack, rolledBack) || other.rolledBack == rolledBack));
}


@override
int get hashCode {
    return Object.hash(runtimeType,added,updated,deleted,conflictCopies,editBeatDelete,repaired,skipped,quarantined,pushed,pending,serverReset,withheld,rolledBack);
}

@override
String toString() {
    return 'SyncResult(added: $added, updated: $updated, deleted: $deleted, conflictCopies: $conflictCopies, editBeatDelete: $editBeatDelete, repaired: $repaired, skipped: $skipped, quarantined: $quarantined, pushed: $pushed, pending: $pending, serverReset: $serverReset, withheld: $withheld, rolledBack: $rolledBack)';
}


}

/// @nodoc
abstract mixin class _$SyncResultCopyWith<$Res> implements $SyncResultCopyWith<$Res> {
  factory _$SyncResultCopyWith(_SyncResult value, $Res Function(_SyncResult) _then) = __$SyncResultCopyWithImpl;
@override @useResult
$Res call({
 int added, int updated, int deleted, int conflictCopies, int editBeatDelete, int repaired, int skipped, int quarantined, int pushed, int pending, bool serverReset, int withheld, int rolledBack
});




}
/// @nodoc
class __$SyncResultCopyWithImpl<$Res>
    implements _$SyncResultCopyWith<$Res> {
  __$SyncResultCopyWithImpl(this._self, this._then);

  final _SyncResult _self;
  final $Res Function(_SyncResult) _then;

/// Create a copy of SyncResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? added = null,Object? updated = null,Object? deleted = null,Object? conflictCopies = null,Object? editBeatDelete = null,Object? repaired = null,Object? skipped = null,Object? quarantined = null,Object? pushed = null,Object? pending = null,Object? serverReset = null,Object? withheld = null,Object? rolledBack = null,}) {
  return _then(_SyncResult(
added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int,updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as int,conflictCopies: null == conflictCopies ? _self.conflictCopies : conflictCopies // ignore: cast_nullable_to_non_nullable
as int,editBeatDelete: null == editBeatDelete ? _self.editBeatDelete : editBeatDelete // ignore: cast_nullable_to_non_nullable
as int,repaired: null == repaired ? _self.repaired : repaired // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,quarantined: null == quarantined ? _self.quarantined : quarantined // ignore: cast_nullable_to_non_nullable
as int,pushed: null == pushed ? _self.pushed : pushed // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,serverReset: null == serverReset ? _self.serverReset : serverReset // ignore: cast_nullable_to_non_nullable
as bool,withheld: null == withheld ? _self.withheld : withheld // ignore: cast_nullable_to_non_nullable
as int,rolledBack: null == rolledBack ? _self.rolledBack : rolledBack // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
