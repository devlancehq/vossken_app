// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'foreign_import_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ForeignImportResult {

 String get folderId; String get folderName; int get added; ImportCounts get counts; NotImportedCounts get notImported;/// The first rows only. [skippedCount] is complete.
 List<RowNote> get skipped; int get skippedCount;/// The first rows only. [warningCount] is complete.
 List<RowNote> get warnings; int get warningCount;
/// Create a copy of ForeignImportResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForeignImportResultCopyWith<ForeignImportResult> get copyWith => _$ForeignImportResultCopyWithImpl<ForeignImportResult>(this as ForeignImportResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ForeignImportResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForeignImportResult&&(identical(other.folderId, _this.folderId) || other.folderId == _this.folderId)&&(identical(other.folderName, _this.folderName) || other.folderName == _this.folderName)&&(identical(other.added, _this.added) || other.added == _this.added)&&(identical(other.counts, _this.counts) || other.counts == _this.counts)&&(identical(other.notImported, _this.notImported) || other.notImported == _this.notImported)&&const DeepCollectionEquality().equals(other.skipped, _this.skipped)&&(identical(other.skippedCount, _this.skippedCount) || other.skippedCount == _this.skippedCount)&&const DeepCollectionEquality().equals(other.warnings, _this.warnings)&&(identical(other.warningCount, _this.warningCount) || other.warningCount == _this.warningCount));
}


@override
int get hashCode {
  final _this = this as ForeignImportResult;
  return Object.hash(runtimeType,_this.folderId,_this.folderName,_this.added,_this.counts,_this.notImported,const DeepCollectionEquality().hash(_this.skipped),_this.skippedCount,const DeepCollectionEquality().hash(_this.warnings),_this.warningCount);
}

@override
String toString() {
  final _this = this as ForeignImportResult;
  return 'ForeignImportResult(folderId: ${_this.folderId}, folderName: ${_this.folderName}, added: ${_this.added}, counts: ${_this.counts}, notImported: ${_this.notImported}, skipped: ${_this.skipped}, skippedCount: ${_this.skippedCount}, warnings: ${_this.warnings}, warningCount: ${_this.warningCount})';
}


}

/// @nodoc
abstract mixin class $ForeignImportResultCopyWith<$Res>  {
  factory $ForeignImportResultCopyWith(ForeignImportResult value, $Res Function(ForeignImportResult) _then) = _$ForeignImportResultCopyWithImpl;
@useResult
$Res call({
 String folderId, String folderName, int added, ImportCounts counts, NotImportedCounts notImported, List<RowNote> skipped, int skippedCount, List<RowNote> warnings, int warningCount
});


$ImportCountsCopyWith<$Res> get counts;$NotImportedCountsCopyWith<$Res> get notImported;

}
/// @nodoc
class _$ForeignImportResultCopyWithImpl<$Res>
    implements $ForeignImportResultCopyWith<$Res> {
  _$ForeignImportResultCopyWithImpl(this._self, this._then);

  final ForeignImportResult _self;
  final $Res Function(ForeignImportResult) _then;

/// Create a copy of ForeignImportResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? folderId = null,Object? folderName = null,Object? added = null,Object? counts = null,Object? notImported = null,Object? skipped = null,Object? skippedCount = null,Object? warnings = null,Object? warningCount = null,}) {
  return _then(ForeignImportResult(
folderId: null == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String,folderName: null == folderName ? _self.folderName : folderName // ignore: cast_nullable_to_non_nullable
as String,added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as ImportCounts,notImported: null == notImported ? _self.notImported : notImported // ignore: cast_nullable_to_non_nullable
as NotImportedCounts,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as List<RowNote>,skippedCount: null == skippedCount ? _self.skippedCount : skippedCount // ignore: cast_nullable_to_non_nullable
as int,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<RowNote>,warningCount: null == warningCount ? _self.warningCount : warningCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of ForeignImportResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImportCountsCopyWith<$Res> get counts {
  
  return $ImportCountsCopyWith<$Res>(_self.counts, (value) {
    return _then(_self.copyWith(counts: value));
  });
}/// Create a copy of ForeignImportResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotImportedCountsCopyWith<$Res> get notImported {
  
  return $NotImportedCountsCopyWith<$Res>(_self.notImported, (value) {
    return _then(_self.copyWith(notImported: value));
  });
}
}


/// Adds pattern-matching-related methods to [ForeignImportResult].
extension ForeignImportResultPatterns on ForeignImportResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ForeignImportResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ForeignImportResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ForeignImportResult value)  $default,){
final _that = this;
switch (_that) {
case _ForeignImportResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ForeignImportResult value)?  $default,){
final _that = this;
switch (_that) {
case _ForeignImportResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String folderId,  String folderName,  int added,  ImportCounts counts,  NotImportedCounts notImported,  List<RowNote> skipped,  int skippedCount,  List<RowNote> warnings,  int warningCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ForeignImportResult() when $default != null:
return $default(_that.folderId,_that.folderName,_that.added,_that.counts,_that.notImported,_that.skipped,_that.skippedCount,_that.warnings,_that.warningCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String folderId,  String folderName,  int added,  ImportCounts counts,  NotImportedCounts notImported,  List<RowNote> skipped,  int skippedCount,  List<RowNote> warnings,  int warningCount)  $default,) {final _that = this;
switch (_that) {
case _ForeignImportResult():
return $default(_that.folderId,_that.folderName,_that.added,_that.counts,_that.notImported,_that.skipped,_that.skippedCount,_that.warnings,_that.warningCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String folderId,  String folderName,  int added,  ImportCounts counts,  NotImportedCounts notImported,  List<RowNote> skipped,  int skippedCount,  List<RowNote> warnings,  int warningCount)?  $default,) {final _that = this;
switch (_that) {
case _ForeignImportResult() when $default != null:
return $default(_that.folderId,_that.folderName,_that.added,_that.counts,_that.notImported,_that.skipped,_that.skippedCount,_that.warnings,_that.warningCount);case _:
  return null;

}
}

}

/// @nodoc


class _ForeignImportResult extends ForeignImportResult {
  const _ForeignImportResult({required this.folderId, required this.folderName, required this.added, this.counts = const ImportCounts(), this.notImported = const NotImportedCounts(),  List<RowNote> skipped = const <RowNote>[], this.skippedCount = 0,  List<RowNote> warnings = const <RowNote>[], this.warningCount = 0}): _skipped = skipped,_warnings = warnings,super._();
  

@override final  String folderId;
@override final  String folderName;
@override final  int added;
@override@JsonKey() final  ImportCounts counts;
@override@JsonKey() final  NotImportedCounts notImported;
/// The first rows only. [skippedCount] is complete.
 final  List<RowNote> _skipped;
/// The first rows only. [skippedCount] is complete.
@override@JsonKey() List<RowNote> get skipped {
  if (_skipped is EqualUnmodifiableListView) return _skipped;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skipped);
}

@override@JsonKey() final  int skippedCount;
/// The first rows only. [warningCount] is complete.
 final  List<RowNote> _warnings;
/// The first rows only. [warningCount] is complete.
@override@JsonKey() List<RowNote> get warnings {
  if (_warnings is EqualUnmodifiableListView) return _warnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warnings);
}

@override@JsonKey() final  int warningCount;

/// Create a copy of ForeignImportResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForeignImportResultCopyWith<_ForeignImportResult> get copyWith => __$ForeignImportResultCopyWithImpl<_ForeignImportResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForeignImportResult&&(identical(other.folderId, folderId) || other.folderId == folderId)&&(identical(other.folderName, folderName) || other.folderName == folderName)&&(identical(other.added, added) || other.added == added)&&(identical(other.counts, counts) || other.counts == counts)&&(identical(other.notImported, notImported) || other.notImported == notImported)&&const DeepCollectionEquality().equals(other.skipped, _skipped)&&(identical(other.skippedCount, skippedCount) || other.skippedCount == skippedCount)&&const DeepCollectionEquality().equals(other.warnings, _warnings)&&(identical(other.warningCount, warningCount) || other.warningCount == warningCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,folderId,folderName,added,counts,notImported,const DeepCollectionEquality().hash(_skipped),skippedCount,const DeepCollectionEquality().hash(_warnings),warningCount);
}

@override
String toString() {
    return 'ForeignImportResult(folderId: $folderId, folderName: $folderName, added: $added, counts: $counts, notImported: $notImported, skipped: $skipped, skippedCount: $skippedCount, warnings: $warnings, warningCount: $warningCount)';
}


}

/// @nodoc
abstract mixin class _$ForeignImportResultCopyWith<$Res> implements $ForeignImportResultCopyWith<$Res> {
  factory _$ForeignImportResultCopyWith(_ForeignImportResult value, $Res Function(_ForeignImportResult) _then) = __$ForeignImportResultCopyWithImpl;
@override @useResult
$Res call({
 String folderId, String folderName, int added, ImportCounts counts, NotImportedCounts notImported, List<RowNote> skipped, int skippedCount, List<RowNote> warnings, int warningCount
});


@override $ImportCountsCopyWith<$Res> get counts;@override $NotImportedCountsCopyWith<$Res> get notImported;

}
/// @nodoc
class __$ForeignImportResultCopyWithImpl<$Res>
    implements _$ForeignImportResultCopyWith<$Res> {
  __$ForeignImportResultCopyWithImpl(this._self, this._then);

  final _ForeignImportResult _self;
  final $Res Function(_ForeignImportResult) _then;

/// Create a copy of ForeignImportResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? folderId = null,Object? folderName = null,Object? added = null,Object? counts = null,Object? notImported = null,Object? skipped = null,Object? skippedCount = null,Object? warnings = null,Object? warningCount = null,}) {
  return _then(_ForeignImportResult(
folderId: null == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String,folderName: null == folderName ? _self.folderName : folderName // ignore: cast_nullable_to_non_nullable
as String,added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as ImportCounts,notImported: null == notImported ? _self.notImported : notImported // ignore: cast_nullable_to_non_nullable
as NotImportedCounts,skipped: null == skipped ? _self._skipped : skipped // ignore: cast_nullable_to_non_nullable
as List<RowNote>,skippedCount: null == skippedCount ? _self.skippedCount : skippedCount // ignore: cast_nullable_to_non_nullable
as int,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<RowNote>,warningCount: null == warningCount ? _self.warningCount : warningCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of ForeignImportResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImportCountsCopyWith<$Res> get counts {
  
  return $ImportCountsCopyWith<$Res>(_self.counts, (value) {
    return _then(_self.copyWith(counts: value));
  });
}/// Create a copy of ForeignImportResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotImportedCountsCopyWith<$Res> get notImported {
  
  return $NotImportedCountsCopyWith<$Res>(_self.notImported, (value) {
    return _then(_self.copyWith(notImported: value));
  });
}
}

// dart format on
