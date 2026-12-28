// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_conflict.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ItemConflict {

 ItemSummary get item; ItemSummary get copy;/// Of the version that became [item]. Null when unknown.
 VersionOrigin? get itemOrigin;/// Of the version in [copy]. Null when unknown.
 VersionOrigin? get copyOrigin;
/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemConflictCopyWith<ItemConflict> get copyWith => _$ItemConflictCopyWithImpl<ItemConflict>(this as ItemConflict, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ItemConflict;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemConflict&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.copy, _this.copy) || other.copy == _this.copy)&&(identical(other.itemOrigin, _this.itemOrigin) || other.itemOrigin == _this.itemOrigin)&&(identical(other.copyOrigin, _this.copyOrigin) || other.copyOrigin == _this.copyOrigin));
}


@override
int get hashCode {
  final _this = this as ItemConflict;
  return Object.hash(runtimeType,_this.item,_this.copy,_this.itemOrigin,_this.copyOrigin);
}



}

/// @nodoc
abstract mixin class $ItemConflictCopyWith<$Res>  {
  factory $ItemConflictCopyWith(ItemConflict value, $Res Function(ItemConflict) _then) = _$ItemConflictCopyWithImpl;
@useResult
$Res call({
 ItemSummary item, ItemSummary copy, VersionOrigin? itemOrigin, VersionOrigin? copyOrigin
});


$ItemSummaryCopyWith<$Res> get item;$ItemSummaryCopyWith<$Res> get copy;$VersionOriginCopyWith<$Res>? get itemOrigin;$VersionOriginCopyWith<$Res>? get copyOrigin;

}
/// @nodoc
class _$ItemConflictCopyWithImpl<$Res>
    implements $ItemConflictCopyWith<$Res> {
  _$ItemConflictCopyWithImpl(this._self, this._then);

  final ItemConflict _self;
  final $Res Function(ItemConflict) _then;

/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? item = null,Object? copy = null,Object? itemOrigin = freezed,Object? copyOrigin = freezed,}) {
  return _then(ItemConflict(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as ItemSummary,copy: null == copy ? _self.copy : copy // ignore: cast_nullable_to_non_nullable
as ItemSummary,itemOrigin: freezed == itemOrigin ? _self.itemOrigin : itemOrigin // ignore: cast_nullable_to_non_nullable
as VersionOrigin?,copyOrigin: freezed == copyOrigin ? _self.copyOrigin : copyOrigin // ignore: cast_nullable_to_non_nullable
as VersionOrigin?,
  ));
}
/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemSummaryCopyWith<$Res> get item {
  
  return $ItemSummaryCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemSummaryCopyWith<$Res> get copy {
  
  return $ItemSummaryCopyWith<$Res>(_self.copy, (value) {
    return _then(_self.copyWith(copy: value));
  });
}/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VersionOriginCopyWith<$Res>? get itemOrigin {
    if (_self.itemOrigin == null) {
    return null;
  }

  return $VersionOriginCopyWith<$Res>(_self.itemOrigin!, (value) {
    return _then(_self.copyWith(itemOrigin: value));
  });
}/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VersionOriginCopyWith<$Res>? get copyOrigin {
    if (_self.copyOrigin == null) {
    return null;
  }

  return $VersionOriginCopyWith<$Res>(_self.copyOrigin!, (value) {
    return _then(_self.copyWith(copyOrigin: value));
  });
}
}


/// Adds pattern-matching-related methods to [ItemConflict].
extension ItemConflictPatterns on ItemConflict {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemConflict value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemConflict() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemConflict value)  $default,){
final _that = this;
switch (_that) {
case _ItemConflict():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemConflict value)?  $default,){
final _that = this;
switch (_that) {
case _ItemConflict() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ItemSummary item,  ItemSummary copy,  VersionOrigin? itemOrigin,  VersionOrigin? copyOrigin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemConflict() when $default != null:
return $default(_that.item,_that.copy,_that.itemOrigin,_that.copyOrigin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ItemSummary item,  ItemSummary copy,  VersionOrigin? itemOrigin,  VersionOrigin? copyOrigin)  $default,) {final _that = this;
switch (_that) {
case _ItemConflict():
return $default(_that.item,_that.copy,_that.itemOrigin,_that.copyOrigin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ItemSummary item,  ItemSummary copy,  VersionOrigin? itemOrigin,  VersionOrigin? copyOrigin)?  $default,) {final _that = this;
switch (_that) {
case _ItemConflict() when $default != null:
return $default(_that.item,_that.copy,_that.itemOrigin,_that.copyOrigin);case _:
  return null;

}
}

}

/// @nodoc


class _ItemConflict implements ItemConflict {
  const _ItemConflict({required this.item, required this.copy, this.itemOrigin, this.copyOrigin});
  

@override final  ItemSummary item;
@override final  ItemSummary copy;
/// Of the version that became [item]. Null when unknown.
@override final  VersionOrigin? itemOrigin;
/// Of the version in [copy]. Null when unknown.
@override final  VersionOrigin? copyOrigin;

/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemConflictCopyWith<_ItemConflict> get copyWith => __$ItemConflictCopyWithImpl<_ItemConflict>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemConflict&&(identical(other.item, item) || other.item == item)&&(identical(other.copy, copy) || other.copy == copy)&&(identical(other.itemOrigin, itemOrigin) || other.itemOrigin == itemOrigin)&&(identical(other.copyOrigin, copyOrigin) || other.copyOrigin == copyOrigin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item,copy,itemOrigin,copyOrigin);
}



}

/// @nodoc
abstract mixin class _$ItemConflictCopyWith<$Res> implements $ItemConflictCopyWith<$Res> {
  factory _$ItemConflictCopyWith(_ItemConflict value, $Res Function(_ItemConflict) _then) = __$ItemConflictCopyWithImpl;
@override @useResult
$Res call({
 ItemSummary item, ItemSummary copy, VersionOrigin? itemOrigin, VersionOrigin? copyOrigin
});


@override $ItemSummaryCopyWith<$Res> get item;@override $ItemSummaryCopyWith<$Res> get copy;@override $VersionOriginCopyWith<$Res>? get itemOrigin;@override $VersionOriginCopyWith<$Res>? get copyOrigin;

}
/// @nodoc
class __$ItemConflictCopyWithImpl<$Res>
    implements _$ItemConflictCopyWith<$Res> {
  __$ItemConflictCopyWithImpl(this._self, this._then);

  final _ItemConflict _self;
  final $Res Function(_ItemConflict) _then;

/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? item = null,Object? copy = null,Object? itemOrigin = freezed,Object? copyOrigin = freezed,}) {
  return _then(_ItemConflict(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as ItemSummary,copy: null == copy ? _self.copy : copy // ignore: cast_nullable_to_non_nullable
as ItemSummary,itemOrigin: freezed == itemOrigin ? _self.itemOrigin : itemOrigin // ignore: cast_nullable_to_non_nullable
as VersionOrigin?,copyOrigin: freezed == copyOrigin ? _self.copyOrigin : copyOrigin // ignore: cast_nullable_to_non_nullable
as VersionOrigin?,
  ));
}

/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemSummaryCopyWith<$Res> get item {
  
  return $ItemSummaryCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemSummaryCopyWith<$Res> get copy {
  
  return $ItemSummaryCopyWith<$Res>(_self.copy, (value) {
    return _then(_self.copyWith(copy: value));
  });
}/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VersionOriginCopyWith<$Res>? get itemOrigin {
    if (_self.itemOrigin == null) {
    return null;
  }

  return $VersionOriginCopyWith<$Res>(_self.itemOrigin!, (value) {
    return _then(_self.copyWith(itemOrigin: value));
  });
}/// Create a copy of ItemConflict
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VersionOriginCopyWith<$Res>? get copyOrigin {
    if (_self.copyOrigin == null) {
    return null;
  }

  return $VersionOriginCopyWith<$Res>(_self.copyOrigin!, (value) {
    return _then(_self.copyWith(copyOrigin: value));
  });
}
}

// dart format on
