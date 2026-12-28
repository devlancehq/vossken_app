// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'foreign_preview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ForeignPreview {

/// The import is refused if the file no longer matches this.
 String get fileSha256; ForeignApp get app;/// The name of the app that sent the data. Null for a file.
 String? get sender; bool get passwordProtected;/// The file's password is needed first. Nothing else is known yet.
 bool get needsPassword;/// The folder the import will create.
 String get folderName; ImportCounts get counts; NotImportedCounts get notImported; List<ForeignColumn> get columns;/// The first rows only. [skippedCount] is complete.
 List<RowNote> get skipped; int get skippedCount;/// The first rows only. [warningCount] is complete.
 List<RowNote> get warnings; int get warningCount;
/// Create a copy of ForeignPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForeignPreviewCopyWith<ForeignPreview> get copyWith => _$ForeignPreviewCopyWithImpl<ForeignPreview>(this as ForeignPreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ForeignPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForeignPreview&&(identical(other.fileSha256, _this.fileSha256) || other.fileSha256 == _this.fileSha256)&&(identical(other.app, _this.app) || other.app == _this.app)&&(identical(other.sender, _this.sender) || other.sender == _this.sender)&&(identical(other.passwordProtected, _this.passwordProtected) || other.passwordProtected == _this.passwordProtected)&&(identical(other.needsPassword, _this.needsPassword) || other.needsPassword == _this.needsPassword)&&(identical(other.folderName, _this.folderName) || other.folderName == _this.folderName)&&(identical(other.counts, _this.counts) || other.counts == _this.counts)&&(identical(other.notImported, _this.notImported) || other.notImported == _this.notImported)&&const DeepCollectionEquality().equals(other.columns, _this.columns)&&const DeepCollectionEquality().equals(other.skipped, _this.skipped)&&(identical(other.skippedCount, _this.skippedCount) || other.skippedCount == _this.skippedCount)&&const DeepCollectionEquality().equals(other.warnings, _this.warnings)&&(identical(other.warningCount, _this.warningCount) || other.warningCount == _this.warningCount));
}


@override
int get hashCode {
  final _this = this as ForeignPreview;
  return Object.hash(runtimeType,_this.fileSha256,_this.app,_this.sender,_this.passwordProtected,_this.needsPassword,_this.folderName,_this.counts,_this.notImported,const DeepCollectionEquality().hash(_this.columns),const DeepCollectionEquality().hash(_this.skipped),_this.skippedCount,const DeepCollectionEquality().hash(_this.warnings),_this.warningCount);
}



}

/// @nodoc
abstract mixin class $ForeignPreviewCopyWith<$Res>  {
  factory $ForeignPreviewCopyWith(ForeignPreview value, $Res Function(ForeignPreview) _then) = _$ForeignPreviewCopyWithImpl;
@useResult
$Res call({
 String fileSha256, ForeignApp app, String? sender, bool passwordProtected, bool needsPassword, String folderName, ImportCounts counts, NotImportedCounts notImported, List<ForeignColumn> columns, List<RowNote> skipped, int skippedCount, List<RowNote> warnings, int warningCount
});


$ImportCountsCopyWith<$Res> get counts;$NotImportedCountsCopyWith<$Res> get notImported;

}
/// @nodoc
class _$ForeignPreviewCopyWithImpl<$Res>
    implements $ForeignPreviewCopyWith<$Res> {
  _$ForeignPreviewCopyWithImpl(this._self, this._then);

  final ForeignPreview _self;
  final $Res Function(ForeignPreview) _then;

/// Create a copy of ForeignPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileSha256 = null,Object? app = null,Object? sender = freezed,Object? passwordProtected = null,Object? needsPassword = null,Object? folderName = null,Object? counts = null,Object? notImported = null,Object? columns = null,Object? skipped = null,Object? skippedCount = null,Object? warnings = null,Object? warningCount = null,}) {
  return _then(ForeignPreview(
fileSha256: null == fileSha256 ? _self.fileSha256 : fileSha256 // ignore: cast_nullable_to_non_nullable
as String,app: null == app ? _self.app : app // ignore: cast_nullable_to_non_nullable
as ForeignApp,sender: freezed == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as String?,passwordProtected: null == passwordProtected ? _self.passwordProtected : passwordProtected // ignore: cast_nullable_to_non_nullable
as bool,needsPassword: null == needsPassword ? _self.needsPassword : needsPassword // ignore: cast_nullable_to_non_nullable
as bool,folderName: null == folderName ? _self.folderName : folderName // ignore: cast_nullable_to_non_nullable
as String,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as ImportCounts,notImported: null == notImported ? _self.notImported : notImported // ignore: cast_nullable_to_non_nullable
as NotImportedCounts,columns: null == columns ? _self.columns : columns // ignore: cast_nullable_to_non_nullable
as List<ForeignColumn>,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as List<RowNote>,skippedCount: null == skippedCount ? _self.skippedCount : skippedCount // ignore: cast_nullable_to_non_nullable
as int,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<RowNote>,warningCount: null == warningCount ? _self.warningCount : warningCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of ForeignPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImportCountsCopyWith<$Res> get counts {
  
  return $ImportCountsCopyWith<$Res>(_self.counts, (value) {
    return _then(_self.copyWith(counts: value));
  });
}/// Create a copy of ForeignPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotImportedCountsCopyWith<$Res> get notImported {
  
  return $NotImportedCountsCopyWith<$Res>(_self.notImported, (value) {
    return _then(_self.copyWith(notImported: value));
  });
}
}


/// Adds pattern-matching-related methods to [ForeignPreview].
extension ForeignPreviewPatterns on ForeignPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ForeignPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ForeignPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ForeignPreview value)  $default,){
final _that = this;
switch (_that) {
case _ForeignPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ForeignPreview value)?  $default,){
final _that = this;
switch (_that) {
case _ForeignPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fileSha256,  ForeignApp app,  String? sender,  bool passwordProtected,  bool needsPassword,  String folderName,  ImportCounts counts,  NotImportedCounts notImported,  List<ForeignColumn> columns,  List<RowNote> skipped,  int skippedCount,  List<RowNote> warnings,  int warningCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ForeignPreview() when $default != null:
return $default(_that.fileSha256,_that.app,_that.sender,_that.passwordProtected,_that.needsPassword,_that.folderName,_that.counts,_that.notImported,_that.columns,_that.skipped,_that.skippedCount,_that.warnings,_that.warningCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fileSha256,  ForeignApp app,  String? sender,  bool passwordProtected,  bool needsPassword,  String folderName,  ImportCounts counts,  NotImportedCounts notImported,  List<ForeignColumn> columns,  List<RowNote> skipped,  int skippedCount,  List<RowNote> warnings,  int warningCount)  $default,) {final _that = this;
switch (_that) {
case _ForeignPreview():
return $default(_that.fileSha256,_that.app,_that.sender,_that.passwordProtected,_that.needsPassword,_that.folderName,_that.counts,_that.notImported,_that.columns,_that.skipped,_that.skippedCount,_that.warnings,_that.warningCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fileSha256,  ForeignApp app,  String? sender,  bool passwordProtected,  bool needsPassword,  String folderName,  ImportCounts counts,  NotImportedCounts notImported,  List<ForeignColumn> columns,  List<RowNote> skipped,  int skippedCount,  List<RowNote> warnings,  int warningCount)?  $default,) {final _that = this;
switch (_that) {
case _ForeignPreview() when $default != null:
return $default(_that.fileSha256,_that.app,_that.sender,_that.passwordProtected,_that.needsPassword,_that.folderName,_that.counts,_that.notImported,_that.columns,_that.skipped,_that.skippedCount,_that.warnings,_that.warningCount);case _:
  return null;

}
}

}

/// @nodoc


class _ForeignPreview extends ForeignPreview {
  const _ForeignPreview({required this.fileSha256, required this.app, this.sender, required this.passwordProtected, required this.needsPassword, required this.folderName, this.counts = const ImportCounts(), this.notImported = const NotImportedCounts(),  List<ForeignColumn> columns = const <ForeignColumn>[],  List<RowNote> skipped = const <RowNote>[], this.skippedCount = 0,  List<RowNote> warnings = const <RowNote>[], this.warningCount = 0}): _columns = columns,_skipped = skipped,_warnings = warnings,super._();
  

/// The import is refused if the file no longer matches this.
@override final  String fileSha256;
@override final  ForeignApp app;
/// The name of the app that sent the data. Null for a file.
@override final  String? sender;
@override final  bool passwordProtected;
/// The file's password is needed first. Nothing else is known yet.
@override final  bool needsPassword;
/// The folder the import will create.
@override final  String folderName;
@override@JsonKey() final  ImportCounts counts;
@override@JsonKey() final  NotImportedCounts notImported;
 final  List<ForeignColumn> _columns;
@override@JsonKey() List<ForeignColumn> get columns {
  if (_columns is EqualUnmodifiableListView) return _columns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_columns);
}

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

/// Create a copy of ForeignPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForeignPreviewCopyWith<_ForeignPreview> get copyWith => __$ForeignPreviewCopyWithImpl<_ForeignPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForeignPreview&&(identical(other.fileSha256, fileSha256) || other.fileSha256 == fileSha256)&&(identical(other.app, app) || other.app == app)&&(identical(other.sender, sender) || other.sender == sender)&&(identical(other.passwordProtected, passwordProtected) || other.passwordProtected == passwordProtected)&&(identical(other.needsPassword, needsPassword) || other.needsPassword == needsPassword)&&(identical(other.folderName, folderName) || other.folderName == folderName)&&(identical(other.counts, counts) || other.counts == counts)&&(identical(other.notImported, notImported) || other.notImported == notImported)&&const DeepCollectionEquality().equals(other.columns, _columns)&&const DeepCollectionEquality().equals(other.skipped, _skipped)&&(identical(other.skippedCount, skippedCount) || other.skippedCount == skippedCount)&&const DeepCollectionEquality().equals(other.warnings, _warnings)&&(identical(other.warningCount, warningCount) || other.warningCount == warningCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,fileSha256,app,sender,passwordProtected,needsPassword,folderName,counts,notImported,const DeepCollectionEquality().hash(_columns),const DeepCollectionEquality().hash(_skipped),skippedCount,const DeepCollectionEquality().hash(_warnings),warningCount);
}



}

/// @nodoc
abstract mixin class _$ForeignPreviewCopyWith<$Res> implements $ForeignPreviewCopyWith<$Res> {
  factory _$ForeignPreviewCopyWith(_ForeignPreview value, $Res Function(_ForeignPreview) _then) = __$ForeignPreviewCopyWithImpl;
@override @useResult
$Res call({
 String fileSha256, ForeignApp app, String? sender, bool passwordProtected, bool needsPassword, String folderName, ImportCounts counts, NotImportedCounts notImported, List<ForeignColumn> columns, List<RowNote> skipped, int skippedCount, List<RowNote> warnings, int warningCount
});


@override $ImportCountsCopyWith<$Res> get counts;@override $NotImportedCountsCopyWith<$Res> get notImported;

}
/// @nodoc
class __$ForeignPreviewCopyWithImpl<$Res>
    implements _$ForeignPreviewCopyWith<$Res> {
  __$ForeignPreviewCopyWithImpl(this._self, this._then);

  final _ForeignPreview _self;
  final $Res Function(_ForeignPreview) _then;

/// Create a copy of ForeignPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileSha256 = null,Object? app = null,Object? sender = freezed,Object? passwordProtected = null,Object? needsPassword = null,Object? folderName = null,Object? counts = null,Object? notImported = null,Object? columns = null,Object? skipped = null,Object? skippedCount = null,Object? warnings = null,Object? warningCount = null,}) {
  return _then(_ForeignPreview(
fileSha256: null == fileSha256 ? _self.fileSha256 : fileSha256 // ignore: cast_nullable_to_non_nullable
as String,app: null == app ? _self.app : app // ignore: cast_nullable_to_non_nullable
as ForeignApp,sender: freezed == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as String?,passwordProtected: null == passwordProtected ? _self.passwordProtected : passwordProtected // ignore: cast_nullable_to_non_nullable
as bool,needsPassword: null == needsPassword ? _self.needsPassword : needsPassword // ignore: cast_nullable_to_non_nullable
as bool,folderName: null == folderName ? _self.folderName : folderName // ignore: cast_nullable_to_non_nullable
as String,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as ImportCounts,notImported: null == notImported ? _self.notImported : notImported // ignore: cast_nullable_to_non_nullable
as NotImportedCounts,columns: null == columns ? _self._columns : columns // ignore: cast_nullable_to_non_nullable
as List<ForeignColumn>,skipped: null == skipped ? _self._skipped : skipped // ignore: cast_nullable_to_non_nullable
as List<RowNote>,skippedCount: null == skippedCount ? _self.skippedCount : skippedCount // ignore: cast_nullable_to_non_nullable
as int,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<RowNote>,warningCount: null == warningCount ? _self.warningCount : warningCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of ForeignPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImportCountsCopyWith<$Res> get counts {
  
  return $ImportCountsCopyWith<$Res>(_self.counts, (value) {
    return _then(_self.copyWith(counts: value));
  });
}/// Create a copy of ForeignPreview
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
