// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SearchResult {

 ItemSummary get item;/// Null when the item's name alone matches.
 FieldMatch? get match;
/// Create a copy of SearchResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchResultCopyWith<SearchResult> get copyWith => _$SearchResultCopyWithImpl<SearchResult>(this as SearchResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchResult&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.match, _this.match) || other.match == _this.match));
}


@override
int get hashCode {
  final _this = this as SearchResult;
  return Object.hash(runtimeType,_this.item,_this.match);
}

@override
String toString() {
  final _this = this as SearchResult;
  return 'SearchResult(item: ${_this.item}, match: ${_this.match})';
}


}

/// @nodoc
abstract mixin class $SearchResultCopyWith<$Res>  {
  factory $SearchResultCopyWith(SearchResult value, $Res Function(SearchResult) _then) = _$SearchResultCopyWithImpl;
@useResult
$Res call({
 ItemSummary item, FieldMatch? match
});


$ItemSummaryCopyWith<$Res> get item;$FieldMatchCopyWith<$Res>? get match;

}
/// @nodoc
class _$SearchResultCopyWithImpl<$Res>
    implements $SearchResultCopyWith<$Res> {
  _$SearchResultCopyWithImpl(this._self, this._then);

  final SearchResult _self;
  final $Res Function(SearchResult) _then;

/// Create a copy of SearchResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? item = null,Object? match = freezed,}) {
  return _then(SearchResult(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as ItemSummary,match: freezed == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as FieldMatch?,
  ));
}
/// Create a copy of SearchResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemSummaryCopyWith<$Res> get item {
  
  return $ItemSummaryCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}/// Create a copy of SearchResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldMatchCopyWith<$Res>? get match {
    if (_self.match == null) {
    return null;
  }

  return $FieldMatchCopyWith<$Res>(_self.match!, (value) {
    return _then(_self.copyWith(match: value));
  });
}
}


/// Adds pattern-matching-related methods to [SearchResult].
extension SearchResultPatterns on SearchResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchResult value)  $default,){
final _that = this;
switch (_that) {
case _SearchResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchResult value)?  $default,){
final _that = this;
switch (_that) {
case _SearchResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ItemSummary item,  FieldMatch? match)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchResult() when $default != null:
return $default(_that.item,_that.match);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ItemSummary item,  FieldMatch? match)  $default,) {final _that = this;
switch (_that) {
case _SearchResult():
return $default(_that.item,_that.match);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ItemSummary item,  FieldMatch? match)?  $default,) {final _that = this;
switch (_that) {
case _SearchResult() when $default != null:
return $default(_that.item,_that.match);case _:
  return null;

}
}

}

/// @nodoc


class _SearchResult implements SearchResult {
  const _SearchResult({required this.item, this.match});
  

@override final  ItemSummary item;
/// Null when the item's name alone matches.
@override final  FieldMatch? match;

/// Create a copy of SearchResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchResultCopyWith<_SearchResult> get copyWith => __$SearchResultCopyWithImpl<_SearchResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchResult&&(identical(other.item, item) || other.item == item)&&(identical(other.match, match) || other.match == match));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item,match);
}

@override
String toString() {
    return 'SearchResult(item: $item, match: $match)';
}


}

/// @nodoc
abstract mixin class _$SearchResultCopyWith<$Res> implements $SearchResultCopyWith<$Res> {
  factory _$SearchResultCopyWith(_SearchResult value, $Res Function(_SearchResult) _then) = __$SearchResultCopyWithImpl;
@override @useResult
$Res call({
 ItemSummary item, FieldMatch? match
});


@override $ItemSummaryCopyWith<$Res> get item;@override $FieldMatchCopyWith<$Res>? get match;

}
/// @nodoc
class __$SearchResultCopyWithImpl<$Res>
    implements _$SearchResultCopyWith<$Res> {
  __$SearchResultCopyWithImpl(this._self, this._then);

  final _SearchResult _self;
  final $Res Function(_SearchResult) _then;

/// Create a copy of SearchResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? item = null,Object? match = freezed,}) {
  return _then(_SearchResult(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as ItemSummary,match: freezed == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as FieldMatch?,
  ));
}

/// Create a copy of SearchResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemSummaryCopyWith<$Res> get item {
  
  return $ItemSummaryCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}/// Create a copy of SearchResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FieldMatchCopyWith<$Res>? get match {
    if (_self.match == null) {
    return null;
  }

  return $FieldMatchCopyWith<$Res>(_self.match!, (value) {
    return _then(_self.copyWith(match: value));
  });
}
}

/// @nodoc
mixin _$FieldMatch {

 String get label;/// One line of the value around the match. Null if only the label matched.
 String? get text;/// Whether the field holds a hidden value.
 bool get hidden;
/// Create a copy of FieldMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FieldMatchCopyWith<FieldMatch> get copyWith => _$FieldMatchCopyWithImpl<FieldMatch>(this as FieldMatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FieldMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldMatch&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.hidden, _this.hidden) || other.hidden == _this.hidden));
}


@override
int get hashCode {
  final _this = this as FieldMatch;
  return Object.hash(runtimeType,_this.label,_this.text,_this.hidden);
}



}

/// @nodoc
abstract mixin class $FieldMatchCopyWith<$Res>  {
  factory $FieldMatchCopyWith(FieldMatch value, $Res Function(FieldMatch) _then) = _$FieldMatchCopyWithImpl;
@useResult
$Res call({
 String label, String? text, bool hidden
});




}
/// @nodoc
class _$FieldMatchCopyWithImpl<$Res>
    implements $FieldMatchCopyWith<$Res> {
  _$FieldMatchCopyWithImpl(this._self, this._then);

  final FieldMatch _self;
  final $Res Function(FieldMatch) _then;

/// Create a copy of FieldMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? text = freezed,Object? hidden = null,}) {
  return _then(FieldMatch(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FieldMatch].
extension FieldMatchPatterns on FieldMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FieldMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FieldMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FieldMatch value)  $default,){
final _that = this;
switch (_that) {
case _FieldMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FieldMatch value)?  $default,){
final _that = this;
switch (_that) {
case _FieldMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  String? text,  bool hidden)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FieldMatch() when $default != null:
return $default(_that.label,_that.text,_that.hidden);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  String? text,  bool hidden)  $default,) {final _that = this;
switch (_that) {
case _FieldMatch():
return $default(_that.label,_that.text,_that.hidden);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  String? text,  bool hidden)?  $default,) {final _that = this;
switch (_that) {
case _FieldMatch() when $default != null:
return $default(_that.label,_that.text,_that.hidden);case _:
  return null;

}
}

}

/// @nodoc


class _FieldMatch implements FieldMatch {
  const _FieldMatch({required this.label, this.text, required this.hidden});
  

@override final  String label;
/// One line of the value around the match. Null if only the label matched.
@override final  String? text;
/// Whether the field holds a hidden value.
@override final  bool hidden;

/// Create a copy of FieldMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FieldMatchCopyWith<_FieldMatch> get copyWith => __$FieldMatchCopyWithImpl<_FieldMatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FieldMatch&&(identical(other.label, label) || other.label == label)&&(identical(other.text, text) || other.text == text)&&(identical(other.hidden, hidden) || other.hidden == hidden));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,text,hidden);
}



}

/// @nodoc
abstract mixin class _$FieldMatchCopyWith<$Res> implements $FieldMatchCopyWith<$Res> {
  factory _$FieldMatchCopyWith(_FieldMatch value, $Res Function(_FieldMatch) _then) = __$FieldMatchCopyWithImpl;
@override @useResult
$Res call({
 String label, String? text, bool hidden
});




}
/// @nodoc
class __$FieldMatchCopyWithImpl<$Res>
    implements _$FieldMatchCopyWith<$Res> {
  __$FieldMatchCopyWithImpl(this._self, this._then);

  final _FieldMatch _self;
  final $Res Function(_FieldMatch) _then;

/// Create a copy of FieldMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? text = freezed,Object? hidden = null,}) {
  return _then(_FieldMatch(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
