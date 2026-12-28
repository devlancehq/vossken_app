// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'picked_export.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PickedExport {

/// Stands for the file in later calls. Not a path.
 String get handle;/// For display only.
 String get name; bool get canDelete;/// The other app sent it, so there is no file.
 bool get isReceived;
/// Create a copy of PickedExport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PickedExportCopyWith<PickedExport> get copyWith => _$PickedExportCopyWithImpl<PickedExport>(this as PickedExport, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PickedExport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PickedExport&&(identical(other.handle, _this.handle) || other.handle == _this.handle)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.canDelete, _this.canDelete) || other.canDelete == _this.canDelete)&&(identical(other.isReceived, _this.isReceived) || other.isReceived == _this.isReceived));
}


@override
int get hashCode {
  final _this = this as PickedExport;
  return Object.hash(runtimeType,_this.handle,_this.name,_this.canDelete,_this.isReceived);
}



}

/// @nodoc
abstract mixin class $PickedExportCopyWith<$Res>  {
  factory $PickedExportCopyWith(PickedExport value, $Res Function(PickedExport) _then) = _$PickedExportCopyWithImpl;
@useResult
$Res call({
 String handle, String name, bool canDelete, bool isReceived
});




}
/// @nodoc
class _$PickedExportCopyWithImpl<$Res>
    implements $PickedExportCopyWith<$Res> {
  _$PickedExportCopyWithImpl(this._self, this._then);

  final PickedExport _self;
  final $Res Function(PickedExport) _then;

/// Create a copy of PickedExport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? handle = null,Object? name = null,Object? canDelete = null,Object? isReceived = null,}) {
  return _then(PickedExport(
handle: null == handle ? _self.handle : handle // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,canDelete: null == canDelete ? _self.canDelete : canDelete // ignore: cast_nullable_to_non_nullable
as bool,isReceived: null == isReceived ? _self.isReceived : isReceived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PickedExport].
extension PickedExportPatterns on PickedExport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PickedExport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PickedExport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PickedExport value)  $default,){
final _that = this;
switch (_that) {
case _PickedExport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PickedExport value)?  $default,){
final _that = this;
switch (_that) {
case _PickedExport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String handle,  String name,  bool canDelete,  bool isReceived)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PickedExport() when $default != null:
return $default(_that.handle,_that.name,_that.canDelete,_that.isReceived);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String handle,  String name,  bool canDelete,  bool isReceived)  $default,) {final _that = this;
switch (_that) {
case _PickedExport():
return $default(_that.handle,_that.name,_that.canDelete,_that.isReceived);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String handle,  String name,  bool canDelete,  bool isReceived)?  $default,) {final _that = this;
switch (_that) {
case _PickedExport() when $default != null:
return $default(_that.handle,_that.name,_that.canDelete,_that.isReceived);case _:
  return null;

}
}

}

/// @nodoc


class _PickedExport extends PickedExport {
  const _PickedExport({required this.handle, required this.name, required this.canDelete, this.isReceived = false}): super._();
  

/// Stands for the file in later calls. Not a path.
@override final  String handle;
/// For display only.
@override final  String name;
@override final  bool canDelete;
/// The other app sent it, so there is no file.
@override@JsonKey() final  bool isReceived;

/// Create a copy of PickedExport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PickedExportCopyWith<_PickedExport> get copyWith => __$PickedExportCopyWithImpl<_PickedExport>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PickedExport&&(identical(other.handle, handle) || other.handle == handle)&&(identical(other.name, name) || other.name == name)&&(identical(other.canDelete, canDelete) || other.canDelete == canDelete)&&(identical(other.isReceived, isReceived) || other.isReceived == isReceived));
}


@override
int get hashCode {
    return Object.hash(runtimeType,handle,name,canDelete,isReceived);
}



}

/// @nodoc
abstract mixin class _$PickedExportCopyWith<$Res> implements $PickedExportCopyWith<$Res> {
  factory _$PickedExportCopyWith(_PickedExport value, $Res Function(_PickedExport) _then) = __$PickedExportCopyWithImpl;
@override @useResult
$Res call({
 String handle, String name, bool canDelete, bool isReceived
});




}
/// @nodoc
class __$PickedExportCopyWithImpl<$Res>
    implements _$PickedExportCopyWith<$Res> {
  __$PickedExportCopyWithImpl(this._self, this._then);

  final _PickedExport _self;
  final $Res Function(_PickedExport) _then;

/// Create a copy of PickedExport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? handle = null,Object? name = null,Object? canDelete = null,Object? isReceived = null,}) {
  return _then(_PickedExport(
handle: null == handle ? _self.handle : handle // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,canDelete: null == canDelete ? _self.canDelete : canDelete // ignore: cast_nullable_to_non_nullable
as bool,isReceived: null == isReceived ? _self.isReceived : isReceived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
