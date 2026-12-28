// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ItemSummary {

 String get id; String get name; String get subtitle;/// Written by a newer version: name and subtitle are empty.
 bool get unsupported; String get rev;/// Null when unknown.
 DateTime? get createdAt; DateTime? get modifiedAt; ItemIcon get icon;
/// Create a copy of ItemSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemSummaryCopyWith<ItemSummary> get copyWith => _$ItemSummaryCopyWithImpl<ItemSummary>(this as ItemSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ItemSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.unsupported, _this.unsupported) || other.unsupported == _this.unsupported)&&(identical(other.rev, _this.rev) || other.rev == _this.rev)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.modifiedAt, _this.modifiedAt) || other.modifiedAt == _this.modifiedAt)&&(identical(other.icon, _this.icon) || other.icon == _this.icon));
}


@override
int get hashCode {
  final _this = this as ItemSummary;
  return Object.hash(runtimeType,_this.id,_this.name,_this.subtitle,_this.unsupported,_this.rev,_this.createdAt,_this.modifiedAt,_this.icon);
}



}

/// @nodoc
abstract mixin class $ItemSummaryCopyWith<$Res>  {
  factory $ItemSummaryCopyWith(ItemSummary value, $Res Function(ItemSummary) _then) = _$ItemSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String subtitle, bool unsupported, String rev, DateTime? createdAt, DateTime? modifiedAt, ItemIcon icon
});




}
/// @nodoc
class _$ItemSummaryCopyWithImpl<$Res>
    implements $ItemSummaryCopyWith<$Res> {
  _$ItemSummaryCopyWithImpl(this._self, this._then);

  final ItemSummary _self;
  final $Res Function(ItemSummary) _then;

/// Create a copy of ItemSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? subtitle = null,Object? unsupported = null,Object? rev = null,Object? createdAt = freezed,Object? modifiedAt = freezed,Object? icon = null,}) {
  return _then(ItemSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,unsupported: null == unsupported ? _self.unsupported : unsupported // ignore: cast_nullable_to_non_nullable
as bool,rev: null == rev ? _self.rev : rev // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,modifiedAt: freezed == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as ItemIcon,
  ));
}

}


/// Adds pattern-matching-related methods to [ItemSummary].
extension ItemSummaryPatterns on ItemSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemSummary value)  $default,){
final _that = this;
switch (_that) {
case _ItemSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemSummary value)?  $default,){
final _that = this;
switch (_that) {
case _ItemSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String subtitle,  bool unsupported,  String rev,  DateTime? createdAt,  DateTime? modifiedAt,  ItemIcon icon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemSummary() when $default != null:
return $default(_that.id,_that.name,_that.subtitle,_that.unsupported,_that.rev,_that.createdAt,_that.modifiedAt,_that.icon);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String subtitle,  bool unsupported,  String rev,  DateTime? createdAt,  DateTime? modifiedAt,  ItemIcon icon)  $default,) {final _that = this;
switch (_that) {
case _ItemSummary():
return $default(_that.id,_that.name,_that.subtitle,_that.unsupported,_that.rev,_that.createdAt,_that.modifiedAt,_that.icon);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String subtitle,  bool unsupported,  String rev,  DateTime? createdAt,  DateTime? modifiedAt,  ItemIcon icon)?  $default,) {final _that = this;
switch (_that) {
case _ItemSummary() when $default != null:
return $default(_that.id,_that.name,_that.subtitle,_that.unsupported,_that.rev,_that.createdAt,_that.modifiedAt,_that.icon);case _:
  return null;

}
}

}

/// @nodoc


class _ItemSummary implements ItemSummary {
  const _ItemSummary({required this.id, required this.name, required this.subtitle, required this.unsupported, required this.rev, this.createdAt, this.modifiedAt, this.icon = ItemIcon.label});
  

@override final  String id;
@override final  String name;
@override final  String subtitle;
/// Written by a newer version: name and subtitle are empty.
@override final  bool unsupported;
@override final  String rev;
/// Null when unknown.
@override final  DateTime? createdAt;
@override final  DateTime? modifiedAt;
@override@JsonKey() final  ItemIcon icon;

/// Create a copy of ItemSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemSummaryCopyWith<_ItemSummary> get copyWith => __$ItemSummaryCopyWithImpl<_ItemSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.unsupported, unsupported) || other.unsupported == unsupported)&&(identical(other.rev, rev) || other.rev == rev)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.modifiedAt, modifiedAt) || other.modifiedAt == modifiedAt)&&(identical(other.icon, icon) || other.icon == icon));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,subtitle,unsupported,rev,createdAt,modifiedAt,icon);
}



}

/// @nodoc
abstract mixin class _$ItemSummaryCopyWith<$Res> implements $ItemSummaryCopyWith<$Res> {
  factory _$ItemSummaryCopyWith(_ItemSummary value, $Res Function(_ItemSummary) _then) = __$ItemSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String subtitle, bool unsupported, String rev, DateTime? createdAt, DateTime? modifiedAt, ItemIcon icon
});




}
/// @nodoc
class __$ItemSummaryCopyWithImpl<$Res>
    implements _$ItemSummaryCopyWith<$Res> {
  __$ItemSummaryCopyWithImpl(this._self, this._then);

  final _ItemSummary _self;
  final $Res Function(_ItemSummary) _then;

/// Create a copy of ItemSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? subtitle = null,Object? unsupported = null,Object? rev = null,Object? createdAt = freezed,Object? modifiedAt = freezed,Object? icon = null,}) {
  return _then(_ItemSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,unsupported: null == unsupported ? _self.unsupported : unsupported // ignore: cast_nullable_to_non_nullable
as bool,rev: null == rev ? _self.rev : rev // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,modifiedAt: freezed == modifiedAt ? _self.modifiedAt : modifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as ItemIcon,
  ));
}


}

// dart format on
