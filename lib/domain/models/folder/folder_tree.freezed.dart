// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'folder_tree.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FolderTree {

 List<Folder> get folders;
/// Create a copy of FolderTree
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FolderTreeCopyWith<FolderTree> get copyWith => _$FolderTreeCopyWithImpl<FolderTree>(this as FolderTree, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FolderTree;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FolderTree&&const DeepCollectionEquality().equals(other.folders, _this.folders));
}


@override
int get hashCode {
  final _this = this as FolderTree;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.folders));
}

@override
String toString() {
  final _this = this as FolderTree;
  return 'FolderTree(folders: ${_this.folders})';
}


}

/// @nodoc
abstract mixin class $FolderTreeCopyWith<$Res>  {
  factory $FolderTreeCopyWith(FolderTree value, $Res Function(FolderTree) _then) = _$FolderTreeCopyWithImpl;
@useResult
$Res call({
 List<Folder> folders
});




}
/// @nodoc
class _$FolderTreeCopyWithImpl<$Res>
    implements $FolderTreeCopyWith<$Res> {
  _$FolderTreeCopyWithImpl(this._self, this._then);

  final FolderTree _self;
  final $Res Function(FolderTree) _then;

/// Create a copy of FolderTree
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? folders = null,}) {
  return _then(FolderTree(
folders: null == folders ? _self.folders : folders // ignore: cast_nullable_to_non_nullable
as List<Folder>,
  ));
}

}


/// Adds pattern-matching-related methods to [FolderTree].
extension FolderTreePatterns on FolderTree {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FolderTree value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FolderTree() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FolderTree value)  $default,){
final _that = this;
switch (_that) {
case _FolderTree():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FolderTree value)?  $default,){
final _that = this;
switch (_that) {
case _FolderTree() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Folder> folders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FolderTree() when $default != null:
return $default(_that.folders);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Folder> folders)  $default,) {final _that = this;
switch (_that) {
case _FolderTree():
return $default(_that.folders);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Folder> folders)?  $default,) {final _that = this;
switch (_that) {
case _FolderTree() when $default != null:
return $default(_that.folders);case _:
  return null;

}
}

}

/// @nodoc


class _FolderTree extends FolderTree {
  const _FolderTree({required  List<Folder> folders}): _folders = folders,super._();
  

 final  List<Folder> _folders;
@override List<Folder> get folders {
  if (_folders is EqualUnmodifiableListView) return _folders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_folders);
}


/// Create a copy of FolderTree
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FolderTreeCopyWith<_FolderTree> get copyWith => __$FolderTreeCopyWithImpl<_FolderTree>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FolderTree&&const DeepCollectionEquality().equals(other.folders, _folders));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_folders));
}

@override
String toString() {
    return 'FolderTree(folders: $folders)';
}


}

/// @nodoc
abstract mixin class _$FolderTreeCopyWith<$Res> implements $FolderTreeCopyWith<$Res> {
  factory _$FolderTreeCopyWith(_FolderTree value, $Res Function(_FolderTree) _then) = __$FolderTreeCopyWithImpl;
@override @useResult
$Res call({
 List<Folder> folders
});




}
/// @nodoc
class __$FolderTreeCopyWithImpl<$Res>
    implements _$FolderTreeCopyWith<$Res> {
  __$FolderTreeCopyWithImpl(this._self, this._then);

  final _FolderTree _self;
  final $Res Function(_FolderTree) _then;

/// Create a copy of FolderTree
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? folders = null,}) {
  return _then(_FolderTree(
folders: null == folders ? _self._folders : folders // ignore: cast_nullable_to_non_nullable
as List<Folder>,
  ));
}


}

// dart format on
