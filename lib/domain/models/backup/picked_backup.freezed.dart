// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'picked_backup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PickedBackup {

/// Of the copy.
 String get path;/// Of the original file.
 String get name;
/// Create a copy of PickedBackup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PickedBackupCopyWith<PickedBackup> get copyWith => _$PickedBackupCopyWithImpl<PickedBackup>(this as PickedBackup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PickedBackup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PickedBackup&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.name, _this.name) || other.name == _this.name));
}


@override
int get hashCode {
  final _this = this as PickedBackup;
  return Object.hash(runtimeType,_this.path,_this.name);
}

@override
String toString() {
  final _this = this as PickedBackup;
  return 'PickedBackup(path: ${_this.path}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $PickedBackupCopyWith<$Res>  {
  factory $PickedBackupCopyWith(PickedBackup value, $Res Function(PickedBackup) _then) = _$PickedBackupCopyWithImpl;
@useResult
$Res call({
 String path, String name
});




}
/// @nodoc
class _$PickedBackupCopyWithImpl<$Res>
    implements $PickedBackupCopyWith<$Res> {
  _$PickedBackupCopyWithImpl(this._self, this._then);

  final PickedBackup _self;
  final $Res Function(PickedBackup) _then;

/// Create a copy of PickedBackup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? name = null,}) {
  return _then(PickedBackup(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PickedBackup].
extension PickedBackupPatterns on PickedBackup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PickedBackup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PickedBackup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PickedBackup value)  $default,){
final _that = this;
switch (_that) {
case _PickedBackup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PickedBackup value)?  $default,){
final _that = this;
switch (_that) {
case _PickedBackup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PickedBackup() when $default != null:
return $default(_that.path,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  String name)  $default,) {final _that = this;
switch (_that) {
case _PickedBackup():
return $default(_that.path,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  String name)?  $default,) {final _that = this;
switch (_that) {
case _PickedBackup() when $default != null:
return $default(_that.path,_that.name);case _:
  return null;

}
}

}

/// @nodoc


class _PickedBackup implements PickedBackup {
  const _PickedBackup({required this.path, required this.name});
  

/// Of the copy.
@override final  String path;
/// Of the original file.
@override final  String name;

/// Create a copy of PickedBackup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PickedBackupCopyWith<_PickedBackup> get copyWith => __$PickedBackupCopyWithImpl<_PickedBackup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PickedBackup&&(identical(other.path, path) || other.path == path)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path,name);
}

@override
String toString() {
    return 'PickedBackup(path: $path, name: $name)';
}


}

/// @nodoc
abstract mixin class _$PickedBackupCopyWith<$Res> implements $PickedBackupCopyWith<$Res> {
  factory _$PickedBackupCopyWith(_PickedBackup value, $Res Function(_PickedBackup) _then) = __$PickedBackupCopyWithImpl;
@override @useResult
$Res call({
 String path, String name
});




}
/// @nodoc
class __$PickedBackupCopyWithImpl<$Res>
    implements _$PickedBackupCopyWith<$Res> {
  __$PickedBackupCopyWithImpl(this._self, this._then);

  final _PickedBackup _self;
  final $Res Function(_PickedBackup) _then;

/// Create a copy of PickedBackup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? name = null,}) {
  return _then(_PickedBackup(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
