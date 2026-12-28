// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'folder_deletion.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FolderDeletion {

 String get name;/// The folder itself, then every folder inside.
 List<String> get folderNames;/// Items in all of these folders.
 int get items;
/// Create a copy of FolderDeletion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FolderDeletionCopyWith<FolderDeletion> get copyWith => _$FolderDeletionCopyWithImpl<FolderDeletion>(this as FolderDeletion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FolderDeletion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FolderDeletion&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.folderNames, _this.folderNames)&&(identical(other.items, _this.items) || other.items == _this.items));
}


@override
int get hashCode {
  final _this = this as FolderDeletion;
  return Object.hash(runtimeType,_this.name,const DeepCollectionEquality().hash(_this.folderNames),_this.items);
}

@override
String toString() {
  final _this = this as FolderDeletion;
  return 'FolderDeletion(name: ${_this.name}, folderNames: ${_this.folderNames}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $FolderDeletionCopyWith<$Res>  {
  factory $FolderDeletionCopyWith(FolderDeletion value, $Res Function(FolderDeletion) _then) = _$FolderDeletionCopyWithImpl;
@useResult
$Res call({
 String name, List<String> folderNames, int items
});




}
/// @nodoc
class _$FolderDeletionCopyWithImpl<$Res>
    implements $FolderDeletionCopyWith<$Res> {
  _$FolderDeletionCopyWithImpl(this._self, this._then);

  final FolderDeletion _self;
  final $Res Function(FolderDeletion) _then;

/// Create a copy of FolderDeletion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? folderNames = null,Object? items = null,}) {
  return _then(FolderDeletion(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,folderNames: null == folderNames ? _self.folderNames : folderNames // ignore: cast_nullable_to_non_nullable
as List<String>,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FolderDeletion].
extension FolderDeletionPatterns on FolderDeletion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FolderDeletion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FolderDeletion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FolderDeletion value)  $default,){
final _that = this;
switch (_that) {
case _FolderDeletion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FolderDeletion value)?  $default,){
final _that = this;
switch (_that) {
case _FolderDeletion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  List<String> folderNames,  int items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FolderDeletion() when $default != null:
return $default(_that.name,_that.folderNames,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  List<String> folderNames,  int items)  $default,) {final _that = this;
switch (_that) {
case _FolderDeletion():
return $default(_that.name,_that.folderNames,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  List<String> folderNames,  int items)?  $default,) {final _that = this;
switch (_that) {
case _FolderDeletion() when $default != null:
return $default(_that.name,_that.folderNames,_that.items);case _:
  return null;

}
}

}

/// @nodoc


class _FolderDeletion extends FolderDeletion {
  const _FolderDeletion({required this.name, required  List<String> folderNames, required this.items}): _folderNames = folderNames,super._();
  

@override final  String name;
/// The folder itself, then every folder inside.
 final  List<String> _folderNames;
/// The folder itself, then every folder inside.
@override List<String> get folderNames {
  if (_folderNames is EqualUnmodifiableListView) return _folderNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_folderNames);
}

/// Items in all of these folders.
@override final  int items;

/// Create a copy of FolderDeletion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FolderDeletionCopyWith<_FolderDeletion> get copyWith => __$FolderDeletionCopyWithImpl<_FolderDeletion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FolderDeletion&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.folderNames, _folderNames)&&(identical(other.items, items) || other.items == items));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_folderNames),items);
}

@override
String toString() {
    return 'FolderDeletion(name: $name, folderNames: $folderNames, items: $items)';
}


}

/// @nodoc
abstract mixin class _$FolderDeletionCopyWith<$Res> implements $FolderDeletionCopyWith<$Res> {
  factory _$FolderDeletionCopyWith(_FolderDeletion value, $Res Function(_FolderDeletion) _then) = __$FolderDeletionCopyWithImpl;
@override @useResult
$Res call({
 String name, List<String> folderNames, int items
});




}
/// @nodoc
class __$FolderDeletionCopyWithImpl<$Res>
    implements _$FolderDeletionCopyWith<$Res> {
  __$FolderDeletionCopyWithImpl(this._self, this._then);

  final _FolderDeletion _self;
  final $Res Function(_FolderDeletion) _then;

/// Create a copy of FolderDeletion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? folderNames = null,Object? items = null,}) {
  return _then(_FolderDeletion(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,folderNames: null == folderNames ? _self._folderNames : folderNames // ignore: cast_nullable_to_non_nullable
as List<String>,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
