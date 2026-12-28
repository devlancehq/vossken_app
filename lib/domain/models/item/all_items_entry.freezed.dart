// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'all_items_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AllItemsEntry {

 ItemSummary get item;/// Null at the top level.
 String? get folderId;/// Folder names from the top. Empty at the top level.
 List<String> get folderPath;
/// Create a copy of AllItemsEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AllItemsEntryCopyWith<AllItemsEntry> get copyWith => _$AllItemsEntryCopyWithImpl<AllItemsEntry>(this as AllItemsEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AllItemsEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AllItemsEntry&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.folderId, _this.folderId) || other.folderId == _this.folderId)&&const DeepCollectionEquality().equals(other.folderPath, _this.folderPath));
}


@override
int get hashCode {
  final _this = this as AllItemsEntry;
  return Object.hash(runtimeType,_this.item,_this.folderId,const DeepCollectionEquality().hash(_this.folderPath));
}

@override
String toString() {
  final _this = this as AllItemsEntry;
  return 'AllItemsEntry(item: ${_this.item}, folderId: ${_this.folderId}, folderPath: ${_this.folderPath})';
}


}

/// @nodoc
abstract mixin class $AllItemsEntryCopyWith<$Res>  {
  factory $AllItemsEntryCopyWith(AllItemsEntry value, $Res Function(AllItemsEntry) _then) = _$AllItemsEntryCopyWithImpl;
@useResult
$Res call({
 ItemSummary item, String? folderId, List<String> folderPath
});


$ItemSummaryCopyWith<$Res> get item;

}
/// @nodoc
class _$AllItemsEntryCopyWithImpl<$Res>
    implements $AllItemsEntryCopyWith<$Res> {
  _$AllItemsEntryCopyWithImpl(this._self, this._then);

  final AllItemsEntry _self;
  final $Res Function(AllItemsEntry) _then;

/// Create a copy of AllItemsEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? item = null,Object? folderId = freezed,Object? folderPath = null,}) {
  return _then(AllItemsEntry(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as ItemSummary,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,folderPath: null == folderPath ? _self.folderPath : folderPath // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of AllItemsEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemSummaryCopyWith<$Res> get item {
  
  return $ItemSummaryCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}


/// Adds pattern-matching-related methods to [AllItemsEntry].
extension AllItemsEntryPatterns on AllItemsEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AllItemsEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AllItemsEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AllItemsEntry value)  $default,){
final _that = this;
switch (_that) {
case _AllItemsEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AllItemsEntry value)?  $default,){
final _that = this;
switch (_that) {
case _AllItemsEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ItemSummary item,  String? folderId,  List<String> folderPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AllItemsEntry() when $default != null:
return $default(_that.item,_that.folderId,_that.folderPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ItemSummary item,  String? folderId,  List<String> folderPath)  $default,) {final _that = this;
switch (_that) {
case _AllItemsEntry():
return $default(_that.item,_that.folderId,_that.folderPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ItemSummary item,  String? folderId,  List<String> folderPath)?  $default,) {final _that = this;
switch (_that) {
case _AllItemsEntry() when $default != null:
return $default(_that.item,_that.folderId,_that.folderPath);case _:
  return null;

}
}

}

/// @nodoc


class _AllItemsEntry implements AllItemsEntry {
  const _AllItemsEntry({required this.item, required this.folderId, required  List<String> folderPath}): _folderPath = folderPath;
  

@override final  ItemSummary item;
/// Null at the top level.
@override final  String? folderId;
/// Folder names from the top. Empty at the top level.
 final  List<String> _folderPath;
/// Folder names from the top. Empty at the top level.
@override List<String> get folderPath {
  if (_folderPath is EqualUnmodifiableListView) return _folderPath;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_folderPath);
}


/// Create a copy of AllItemsEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AllItemsEntryCopyWith<_AllItemsEntry> get copyWith => __$AllItemsEntryCopyWithImpl<_AllItemsEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AllItemsEntry&&(identical(other.item, item) || other.item == item)&&(identical(other.folderId, folderId) || other.folderId == folderId)&&const DeepCollectionEquality().equals(other.folderPath, _folderPath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item,folderId,const DeepCollectionEquality().hash(_folderPath));
}

@override
String toString() {
    return 'AllItemsEntry(item: $item, folderId: $folderId, folderPath: $folderPath)';
}


}

/// @nodoc
abstract mixin class _$AllItemsEntryCopyWith<$Res> implements $AllItemsEntryCopyWith<$Res> {
  factory _$AllItemsEntryCopyWith(_AllItemsEntry value, $Res Function(_AllItemsEntry) _then) = __$AllItemsEntryCopyWithImpl;
@override @useResult
$Res call({
 ItemSummary item, String? folderId, List<String> folderPath
});


@override $ItemSummaryCopyWith<$Res> get item;

}
/// @nodoc
class __$AllItemsEntryCopyWithImpl<$Res>
    implements _$AllItemsEntryCopyWith<$Res> {
  __$AllItemsEntryCopyWithImpl(this._self, this._then);

  final _AllItemsEntry _self;
  final $Res Function(_AllItemsEntry) _then;

/// Create a copy of AllItemsEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? item = null,Object? folderId = freezed,Object? folderPath = null,}) {
  return _then(_AllItemsEntry(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as ItemSummary,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,folderPath: null == folderPath ? _self._folderPath : folderPath // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of AllItemsEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemSummaryCopyWith<$Res> get item {
  
  return $ItemSummaryCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}

// dart format on
