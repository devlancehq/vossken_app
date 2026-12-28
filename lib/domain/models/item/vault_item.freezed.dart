// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VaultItem {

 String get id;/// Goes back with an edit, a move or a delete. If the item has changed
/// since, nothing is written.
 String get rev; String get name;/// Null at the top level.
 String? get folderId;/// Null when unknown.
 DateTime? get createdAt;/// Written by a newer version: name and fields are empty. It can still be
/// deleted.
 bool get unsupported;/// In display order.
 List<ItemField> get fields;/// The item this one is a conflict copy of.
 String? get conflictOf; ItemIcon get icon;
/// Create a copy of VaultItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultItemCopyWith<VaultItem> get copyWith => _$VaultItemCopyWithImpl<VaultItem>(this as VaultItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VaultItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.rev, _this.rev) || other.rev == _this.rev)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.folderId, _this.folderId) || other.folderId == _this.folderId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.unsupported, _this.unsupported) || other.unsupported == _this.unsupported)&&const DeepCollectionEquality().equals(other.fields, _this.fields)&&(identical(other.conflictOf, _this.conflictOf) || other.conflictOf == _this.conflictOf)&&(identical(other.icon, _this.icon) || other.icon == _this.icon));
}


@override
int get hashCode {
  final _this = this as VaultItem;
  return Object.hash(runtimeType,_this.id,_this.rev,_this.name,_this.folderId,_this.createdAt,_this.unsupported,const DeepCollectionEquality().hash(_this.fields),_this.conflictOf,_this.icon);
}



}

/// @nodoc
abstract mixin class $VaultItemCopyWith<$Res>  {
  factory $VaultItemCopyWith(VaultItem value, $Res Function(VaultItem) _then) = _$VaultItemCopyWithImpl;
@useResult
$Res call({
 String id, String rev, String name, String? folderId, DateTime? createdAt, bool unsupported, List<ItemField> fields, String? conflictOf, ItemIcon icon
});




}
/// @nodoc
class _$VaultItemCopyWithImpl<$Res>
    implements $VaultItemCopyWith<$Res> {
  _$VaultItemCopyWithImpl(this._self, this._then);

  final VaultItem _self;
  final $Res Function(VaultItem) _then;

/// Create a copy of VaultItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? rev = null,Object? name = null,Object? folderId = freezed,Object? createdAt = freezed,Object? unsupported = null,Object? fields = null,Object? conflictOf = freezed,Object? icon = null,}) {
  return _then(VaultItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rev: null == rev ? _self.rev : rev // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unsupported: null == unsupported ? _self.unsupported : unsupported // ignore: cast_nullable_to_non_nullable
as bool,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<ItemField>,conflictOf: freezed == conflictOf ? _self.conflictOf : conflictOf // ignore: cast_nullable_to_non_nullable
as String?,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as ItemIcon,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultItem].
extension VaultItemPatterns on VaultItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultItem value)  $default,){
final _that = this;
switch (_that) {
case _VaultItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultItem value)?  $default,){
final _that = this;
switch (_that) {
case _VaultItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String rev,  String name,  String? folderId,  DateTime? createdAt,  bool unsupported,  List<ItemField> fields,  String? conflictOf,  ItemIcon icon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultItem() when $default != null:
return $default(_that.id,_that.rev,_that.name,_that.folderId,_that.createdAt,_that.unsupported,_that.fields,_that.conflictOf,_that.icon);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String rev,  String name,  String? folderId,  DateTime? createdAt,  bool unsupported,  List<ItemField> fields,  String? conflictOf,  ItemIcon icon)  $default,) {final _that = this;
switch (_that) {
case _VaultItem():
return $default(_that.id,_that.rev,_that.name,_that.folderId,_that.createdAt,_that.unsupported,_that.fields,_that.conflictOf,_that.icon);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String rev,  String name,  String? folderId,  DateTime? createdAt,  bool unsupported,  List<ItemField> fields,  String? conflictOf,  ItemIcon icon)?  $default,) {final _that = this;
switch (_that) {
case _VaultItem() when $default != null:
return $default(_that.id,_that.rev,_that.name,_that.folderId,_that.createdAt,_that.unsupported,_that.fields,_that.conflictOf,_that.icon);case _:
  return null;

}
}

}

/// @nodoc


class _VaultItem extends VaultItem {
  const _VaultItem({required this.id, required this.rev, required this.name, required this.folderId, required this.createdAt, required this.unsupported, required  List<ItemField> fields, this.conflictOf, this.icon = ItemIcon.label}): _fields = fields,super._();
  

@override final  String id;
/// Goes back with an edit, a move or a delete. If the item has changed
/// since, nothing is written.
@override final  String rev;
@override final  String name;
/// Null at the top level.
@override final  String? folderId;
/// Null when unknown.
@override final  DateTime? createdAt;
/// Written by a newer version: name and fields are empty. It can still be
/// deleted.
@override final  bool unsupported;
/// In display order.
 final  List<ItemField> _fields;
/// In display order.
@override List<ItemField> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}

/// The item this one is a conflict copy of.
@override final  String? conflictOf;
@override@JsonKey() final  ItemIcon icon;

/// Create a copy of VaultItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultItemCopyWith<_VaultItem> get copyWith => __$VaultItemCopyWithImpl<_VaultItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultItem&&(identical(other.id, id) || other.id == id)&&(identical(other.rev, rev) || other.rev == rev)&&(identical(other.name, name) || other.name == name)&&(identical(other.folderId, folderId) || other.folderId == folderId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.unsupported, unsupported) || other.unsupported == unsupported)&&const DeepCollectionEquality().equals(other.fields, _fields)&&(identical(other.conflictOf, conflictOf) || other.conflictOf == conflictOf)&&(identical(other.icon, icon) || other.icon == icon));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,rev,name,folderId,createdAt,unsupported,const DeepCollectionEquality().hash(_fields),conflictOf,icon);
}



}

/// @nodoc
abstract mixin class _$VaultItemCopyWith<$Res> implements $VaultItemCopyWith<$Res> {
  factory _$VaultItemCopyWith(_VaultItem value, $Res Function(_VaultItem) _then) = __$VaultItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String rev, String name, String? folderId, DateTime? createdAt, bool unsupported, List<ItemField> fields, String? conflictOf, ItemIcon icon
});




}
/// @nodoc
class __$VaultItemCopyWithImpl<$Res>
    implements _$VaultItemCopyWith<$Res> {
  __$VaultItemCopyWithImpl(this._self, this._then);

  final _VaultItem _self;
  final $Res Function(_VaultItem) _then;

/// Create a copy of VaultItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? rev = null,Object? name = null,Object? folderId = freezed,Object? createdAt = freezed,Object? unsupported = null,Object? fields = null,Object? conflictOf = freezed,Object? icon = null,}) {
  return _then(_VaultItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rev: null == rev ? _self.rev : rev // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unsupported: null == unsupported ? _self.unsupported : unsupported // ignore: cast_nullable_to_non_nullable
as bool,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<ItemField>,conflictOf: freezed == conflictOf ? _self.conflictOf : conflictOf // ignore: cast_nullable_to_non_nullable
as String?,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as ItemIcon,
  ));
}


}

// dart format on
