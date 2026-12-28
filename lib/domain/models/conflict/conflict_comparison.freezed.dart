// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conflict_comparison.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConflictComparison {

 VaultItem get item; VaultItem get copy;/// Null when unknown.
 VersionOrigin? get itemOrigin; VersionOrigin? get copyOrigin;/// Without what marks the copy's name as one.
 bool get sameName; bool get sameFolder; List<FieldComparison> get fields;
/// Create a copy of ConflictComparison
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConflictComparisonCopyWith<ConflictComparison> get copyWith => _$ConflictComparisonCopyWithImpl<ConflictComparison>(this as ConflictComparison, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConflictComparison;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConflictComparison&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.copy, _this.copy) || other.copy == _this.copy)&&(identical(other.itemOrigin, _this.itemOrigin) || other.itemOrigin == _this.itemOrigin)&&(identical(other.copyOrigin, _this.copyOrigin) || other.copyOrigin == _this.copyOrigin)&&(identical(other.sameName, _this.sameName) || other.sameName == _this.sameName)&&(identical(other.sameFolder, _this.sameFolder) || other.sameFolder == _this.sameFolder)&&const DeepCollectionEquality().equals(other.fields, _this.fields));
}


@override
int get hashCode {
  final _this = this as ConflictComparison;
  return Object.hash(runtimeType,_this.item,_this.copy,_this.itemOrigin,_this.copyOrigin,_this.sameName,_this.sameFolder,const DeepCollectionEquality().hash(_this.fields));
}



}

/// @nodoc
abstract mixin class $ConflictComparisonCopyWith<$Res>  {
  factory $ConflictComparisonCopyWith(ConflictComparison value, $Res Function(ConflictComparison) _then) = _$ConflictComparisonCopyWithImpl;
@useResult
$Res call({
 VaultItem item, VaultItem copy, VersionOrigin? itemOrigin, VersionOrigin? copyOrigin, bool sameName, bool sameFolder, List<FieldComparison> fields
});


$VaultItemCopyWith<$Res> get item;$VaultItemCopyWith<$Res> get copy;$VersionOriginCopyWith<$Res>? get itemOrigin;$VersionOriginCopyWith<$Res>? get copyOrigin;

}
/// @nodoc
class _$ConflictComparisonCopyWithImpl<$Res>
    implements $ConflictComparisonCopyWith<$Res> {
  _$ConflictComparisonCopyWithImpl(this._self, this._then);

  final ConflictComparison _self;
  final $Res Function(ConflictComparison) _then;

/// Create a copy of ConflictComparison
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? item = null,Object? copy = null,Object? itemOrigin = freezed,Object? copyOrigin = freezed,Object? sameName = null,Object? sameFolder = null,Object? fields = null,}) {
  return _then(ConflictComparison(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as VaultItem,copy: null == copy ? _self.copy : copy // ignore: cast_nullable_to_non_nullable
as VaultItem,itemOrigin: freezed == itemOrigin ? _self.itemOrigin : itemOrigin // ignore: cast_nullable_to_non_nullable
as VersionOrigin?,copyOrigin: freezed == copyOrigin ? _self.copyOrigin : copyOrigin // ignore: cast_nullable_to_non_nullable
as VersionOrigin?,sameName: null == sameName ? _self.sameName : sameName // ignore: cast_nullable_to_non_nullable
as bool,sameFolder: null == sameFolder ? _self.sameFolder : sameFolder // ignore: cast_nullable_to_non_nullable
as bool,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<FieldComparison>,
  ));
}
/// Create a copy of ConflictComparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VaultItemCopyWith<$Res> get item {
  
  return $VaultItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}/// Create a copy of ConflictComparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VaultItemCopyWith<$Res> get copy {
  
  return $VaultItemCopyWith<$Res>(_self.copy, (value) {
    return _then(_self.copyWith(copy: value));
  });
}/// Create a copy of ConflictComparison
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
}/// Create a copy of ConflictComparison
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


/// Adds pattern-matching-related methods to [ConflictComparison].
extension ConflictComparisonPatterns on ConflictComparison {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConflictComparison value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConflictComparison() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConflictComparison value)  $default,){
final _that = this;
switch (_that) {
case _ConflictComparison():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConflictComparison value)?  $default,){
final _that = this;
switch (_that) {
case _ConflictComparison() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( VaultItem item,  VaultItem copy,  VersionOrigin? itemOrigin,  VersionOrigin? copyOrigin,  bool sameName,  bool sameFolder,  List<FieldComparison> fields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConflictComparison() when $default != null:
return $default(_that.item,_that.copy,_that.itemOrigin,_that.copyOrigin,_that.sameName,_that.sameFolder,_that.fields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( VaultItem item,  VaultItem copy,  VersionOrigin? itemOrigin,  VersionOrigin? copyOrigin,  bool sameName,  bool sameFolder,  List<FieldComparison> fields)  $default,) {final _that = this;
switch (_that) {
case _ConflictComparison():
return $default(_that.item,_that.copy,_that.itemOrigin,_that.copyOrigin,_that.sameName,_that.sameFolder,_that.fields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( VaultItem item,  VaultItem copy,  VersionOrigin? itemOrigin,  VersionOrigin? copyOrigin,  bool sameName,  bool sameFolder,  List<FieldComparison> fields)?  $default,) {final _that = this;
switch (_that) {
case _ConflictComparison() when $default != null:
return $default(_that.item,_that.copy,_that.itemOrigin,_that.copyOrigin,_that.sameName,_that.sameFolder,_that.fields);case _:
  return null;

}
}

}

/// @nodoc


class _ConflictComparison implements ConflictComparison {
  const _ConflictComparison({required this.item, required this.copy, this.itemOrigin, this.copyOrigin, required this.sameName, required this.sameFolder, required  List<FieldComparison> fields}): _fields = fields;
  

@override final  VaultItem item;
@override final  VaultItem copy;
/// Null when unknown.
@override final  VersionOrigin? itemOrigin;
@override final  VersionOrigin? copyOrigin;
/// Without what marks the copy's name as one.
@override final  bool sameName;
@override final  bool sameFolder;
 final  List<FieldComparison> _fields;
@override List<FieldComparison> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}


/// Create a copy of ConflictComparison
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConflictComparisonCopyWith<_ConflictComparison> get copyWith => __$ConflictComparisonCopyWithImpl<_ConflictComparison>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConflictComparison&&(identical(other.item, item) || other.item == item)&&(identical(other.copy, copy) || other.copy == copy)&&(identical(other.itemOrigin, itemOrigin) || other.itemOrigin == itemOrigin)&&(identical(other.copyOrigin, copyOrigin) || other.copyOrigin == copyOrigin)&&(identical(other.sameName, sameName) || other.sameName == sameName)&&(identical(other.sameFolder, sameFolder) || other.sameFolder == sameFolder)&&const DeepCollectionEquality().equals(other.fields, _fields));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item,copy,itemOrigin,copyOrigin,sameName,sameFolder,const DeepCollectionEquality().hash(_fields));
}



}

/// @nodoc
abstract mixin class _$ConflictComparisonCopyWith<$Res> implements $ConflictComparisonCopyWith<$Res> {
  factory _$ConflictComparisonCopyWith(_ConflictComparison value, $Res Function(_ConflictComparison) _then) = __$ConflictComparisonCopyWithImpl;
@override @useResult
$Res call({
 VaultItem item, VaultItem copy, VersionOrigin? itemOrigin, VersionOrigin? copyOrigin, bool sameName, bool sameFolder, List<FieldComparison> fields
});


@override $VaultItemCopyWith<$Res> get item;@override $VaultItemCopyWith<$Res> get copy;@override $VersionOriginCopyWith<$Res>? get itemOrigin;@override $VersionOriginCopyWith<$Res>? get copyOrigin;

}
/// @nodoc
class __$ConflictComparisonCopyWithImpl<$Res>
    implements _$ConflictComparisonCopyWith<$Res> {
  __$ConflictComparisonCopyWithImpl(this._self, this._then);

  final _ConflictComparison _self;
  final $Res Function(_ConflictComparison) _then;

/// Create a copy of ConflictComparison
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? item = null,Object? copy = null,Object? itemOrigin = freezed,Object? copyOrigin = freezed,Object? sameName = null,Object? sameFolder = null,Object? fields = null,}) {
  return _then(_ConflictComparison(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as VaultItem,copy: null == copy ? _self.copy : copy // ignore: cast_nullable_to_non_nullable
as VaultItem,itemOrigin: freezed == itemOrigin ? _self.itemOrigin : itemOrigin // ignore: cast_nullable_to_non_nullable
as VersionOrigin?,copyOrigin: freezed == copyOrigin ? _self.copyOrigin : copyOrigin // ignore: cast_nullable_to_non_nullable
as VersionOrigin?,sameName: null == sameName ? _self.sameName : sameName // ignore: cast_nullable_to_non_nullable
as bool,sameFolder: null == sameFolder ? _self.sameFolder : sameFolder // ignore: cast_nullable_to_non_nullable
as bool,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<FieldComparison>,
  ));
}

/// Create a copy of ConflictComparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VaultItemCopyWith<$Res> get item {
  
  return $VaultItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}/// Create a copy of ConflictComparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VaultItemCopyWith<$Res> get copy {
  
  return $VaultItemCopyWith<$Res>(_self.copy, (value) {
    return _then(_self.copyWith(copy: value));
  });
}/// Create a copy of ConflictComparison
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
}/// Create a copy of ConflictComparison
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

/// @nodoc
mixin _$FieldComparison {

/// Null if only the copy has the field.
 ItemField? get inItem;/// Null if only the item has the field.
 ItemField? get inCopy;/// Hidden values are compared too.
 bool get same;
/// Create a copy of FieldComparison
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FieldComparisonCopyWith<FieldComparison> get copyWith => _$FieldComparisonCopyWithImpl<FieldComparison>(this as FieldComparison, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FieldComparison;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldComparison&&(identical(other.inItem, _this.inItem) || other.inItem == _this.inItem)&&(identical(other.inCopy, _this.inCopy) || other.inCopy == _this.inCopy)&&(identical(other.same, _this.same) || other.same == _this.same));
}


@override
int get hashCode {
  final _this = this as FieldComparison;
  return Object.hash(runtimeType,_this.inItem,_this.inCopy,_this.same);
}



}

/// @nodoc
abstract mixin class $FieldComparisonCopyWith<$Res>  {
  factory $FieldComparisonCopyWith(FieldComparison value, $Res Function(FieldComparison) _then) = _$FieldComparisonCopyWithImpl;
@useResult
$Res call({
 ItemField? inItem, ItemField? inCopy, bool same
});


$ItemFieldCopyWith<$Res>? get inItem;$ItemFieldCopyWith<$Res>? get inCopy;

}
/// @nodoc
class _$FieldComparisonCopyWithImpl<$Res>
    implements $FieldComparisonCopyWith<$Res> {
  _$FieldComparisonCopyWithImpl(this._self, this._then);

  final FieldComparison _self;
  final $Res Function(FieldComparison) _then;

/// Create a copy of FieldComparison
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inItem = freezed,Object? inCopy = freezed,Object? same = null,}) {
  return _then(FieldComparison(
inItem: freezed == inItem ? _self.inItem : inItem // ignore: cast_nullable_to_non_nullable
as ItemField?,inCopy: freezed == inCopy ? _self.inCopy : inCopy // ignore: cast_nullable_to_non_nullable
as ItemField?,same: null == same ? _self.same : same // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of FieldComparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemFieldCopyWith<$Res>? get inItem {
    if (_self.inItem == null) {
    return null;
  }

  return $ItemFieldCopyWith<$Res>(_self.inItem!, (value) {
    return _then(_self.copyWith(inItem: value));
  });
}/// Create a copy of FieldComparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemFieldCopyWith<$Res>? get inCopy {
    if (_self.inCopy == null) {
    return null;
  }

  return $ItemFieldCopyWith<$Res>(_self.inCopy!, (value) {
    return _then(_self.copyWith(inCopy: value));
  });
}
}


/// Adds pattern-matching-related methods to [FieldComparison].
extension FieldComparisonPatterns on FieldComparison {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FieldComparison value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FieldComparison() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FieldComparison value)  $default,){
final _that = this;
switch (_that) {
case _FieldComparison():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FieldComparison value)?  $default,){
final _that = this;
switch (_that) {
case _FieldComparison() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ItemField? inItem,  ItemField? inCopy,  bool same)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FieldComparison() when $default != null:
return $default(_that.inItem,_that.inCopy,_that.same);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ItemField? inItem,  ItemField? inCopy,  bool same)  $default,) {final _that = this;
switch (_that) {
case _FieldComparison():
return $default(_that.inItem,_that.inCopy,_that.same);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ItemField? inItem,  ItemField? inCopy,  bool same)?  $default,) {final _that = this;
switch (_that) {
case _FieldComparison() when $default != null:
return $default(_that.inItem,_that.inCopy,_that.same);case _:
  return null;

}
}

}

/// @nodoc


class _FieldComparison extends FieldComparison {
  const _FieldComparison({this.inItem, this.inCopy, required this.same}): super._();
  

/// Null if only the copy has the field.
@override final  ItemField? inItem;
/// Null if only the item has the field.
@override final  ItemField? inCopy;
/// Hidden values are compared too.
@override final  bool same;

/// Create a copy of FieldComparison
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FieldComparisonCopyWith<_FieldComparison> get copyWith => __$FieldComparisonCopyWithImpl<_FieldComparison>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FieldComparison&&(identical(other.inItem, inItem) || other.inItem == inItem)&&(identical(other.inCopy, inCopy) || other.inCopy == inCopy)&&(identical(other.same, same) || other.same == same));
}


@override
int get hashCode {
    return Object.hash(runtimeType,inItem,inCopy,same);
}



}

/// @nodoc
abstract mixin class _$FieldComparisonCopyWith<$Res> implements $FieldComparisonCopyWith<$Res> {
  factory _$FieldComparisonCopyWith(_FieldComparison value, $Res Function(_FieldComparison) _then) = __$FieldComparisonCopyWithImpl;
@override @useResult
$Res call({
 ItemField? inItem, ItemField? inCopy, bool same
});


@override $ItemFieldCopyWith<$Res>? get inItem;@override $ItemFieldCopyWith<$Res>? get inCopy;

}
/// @nodoc
class __$FieldComparisonCopyWithImpl<$Res>
    implements _$FieldComparisonCopyWith<$Res> {
  __$FieldComparisonCopyWithImpl(this._self, this._then);

  final _FieldComparison _self;
  final $Res Function(_FieldComparison) _then;

/// Create a copy of FieldComparison
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inItem = freezed,Object? inCopy = freezed,Object? same = null,}) {
  return _then(_FieldComparison(
inItem: freezed == inItem ? _self.inItem : inItem // ignore: cast_nullable_to_non_nullable
as ItemField?,inCopy: freezed == inCopy ? _self.inCopy : inCopy // ignore: cast_nullable_to_non_nullable
as ItemField?,same: null == same ? _self.same : same // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of FieldComparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemFieldCopyWith<$Res>? get inItem {
    if (_self.inItem == null) {
    return null;
  }

  return $ItemFieldCopyWith<$Res>(_self.inItem!, (value) {
    return _then(_self.copyWith(inItem: value));
  });
}/// Create a copy of FieldComparison
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemFieldCopyWith<$Res>? get inCopy {
    if (_self.inCopy == null) {
    return null;
  }

  return $ItemFieldCopyWith<$Res>(_self.inCopy!, (value) {
    return _then(_self.copyWith(inCopy: value));
  });
}
}

// dart format on
