// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scan_prompt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScanPrompt {

 String get title;/// Shown under the viewfinder.
 String get hint;/// Shown below [hint], smaller.
 String get details; String get close;/// A second button that closes the scanner, to type the code instead.
 String get instead;/// Names the button for the light.
 String get torch;/// iOS: shown instead of the camera while the screen is captured.
 String get hidden;
/// Create a copy of ScanPrompt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScanPromptCopyWith<ScanPrompt> get copyWith => _$ScanPromptCopyWithImpl<ScanPrompt>(this as ScanPrompt, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScanPrompt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScanPrompt&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.hint, _this.hint) || other.hint == _this.hint)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.close, _this.close) || other.close == _this.close)&&(identical(other.instead, _this.instead) || other.instead == _this.instead)&&(identical(other.torch, _this.torch) || other.torch == _this.torch)&&(identical(other.hidden, _this.hidden) || other.hidden == _this.hidden));
}


@override
int get hashCode {
  final _this = this as ScanPrompt;
  return Object.hash(runtimeType,_this.title,_this.hint,_this.details,_this.close,_this.instead,_this.torch,_this.hidden);
}

@override
String toString() {
  final _this = this as ScanPrompt;
  return 'ScanPrompt(title: ${_this.title}, hint: ${_this.hint}, details: ${_this.details}, close: ${_this.close}, instead: ${_this.instead}, torch: ${_this.torch}, hidden: ${_this.hidden})';
}


}

/// @nodoc
abstract mixin class $ScanPromptCopyWith<$Res>  {
  factory $ScanPromptCopyWith(ScanPrompt value, $Res Function(ScanPrompt) _then) = _$ScanPromptCopyWithImpl;
@useResult
$Res call({
 String title, String hint, String details, String close, String instead, String torch, String hidden
});




}
/// @nodoc
class _$ScanPromptCopyWithImpl<$Res>
    implements $ScanPromptCopyWith<$Res> {
  _$ScanPromptCopyWithImpl(this._self, this._then);

  final ScanPrompt _self;
  final $Res Function(ScanPrompt) _then;

/// Create a copy of ScanPrompt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? hint = null,Object? details = null,Object? close = null,Object? instead = null,Object? torch = null,Object? hidden = null,}) {
  return _then(ScanPrompt(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,hint: null == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String,close: null == close ? _self.close : close // ignore: cast_nullable_to_non_nullable
as String,instead: null == instead ? _self.instead : instead // ignore: cast_nullable_to_non_nullable
as String,torch: null == torch ? _self.torch : torch // ignore: cast_nullable_to_non_nullable
as String,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ScanPrompt].
extension ScanPromptPatterns on ScanPrompt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScanPrompt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScanPrompt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScanPrompt value)  $default,){
final _that = this;
switch (_that) {
case _ScanPrompt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScanPrompt value)?  $default,){
final _that = this;
switch (_that) {
case _ScanPrompt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String hint,  String details,  String close,  String instead,  String torch,  String hidden)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScanPrompt() when $default != null:
return $default(_that.title,_that.hint,_that.details,_that.close,_that.instead,_that.torch,_that.hidden);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String hint,  String details,  String close,  String instead,  String torch,  String hidden)  $default,) {final _that = this;
switch (_that) {
case _ScanPrompt():
return $default(_that.title,_that.hint,_that.details,_that.close,_that.instead,_that.torch,_that.hidden);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String hint,  String details,  String close,  String instead,  String torch,  String hidden)?  $default,) {final _that = this;
switch (_that) {
case _ScanPrompt() when $default != null:
return $default(_that.title,_that.hint,_that.details,_that.close,_that.instead,_that.torch,_that.hidden);case _:
  return null;

}
}

}

/// @nodoc


class _ScanPrompt implements ScanPrompt {
  const _ScanPrompt({required this.title, required this.hint, required this.details, required this.close, required this.instead, required this.torch, required this.hidden});
  

@override final  String title;
/// Shown under the viewfinder.
@override final  String hint;
/// Shown below [hint], smaller.
@override final  String details;
@override final  String close;
/// A second button that closes the scanner, to type the code instead.
@override final  String instead;
/// Names the button for the light.
@override final  String torch;
/// iOS: shown instead of the camera while the screen is captured.
@override final  String hidden;

/// Create a copy of ScanPrompt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScanPromptCopyWith<_ScanPrompt> get copyWith => __$ScanPromptCopyWithImpl<_ScanPrompt>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScanPrompt&&(identical(other.title, title) || other.title == title)&&(identical(other.hint, hint) || other.hint == hint)&&(identical(other.details, details) || other.details == details)&&(identical(other.close, close) || other.close == close)&&(identical(other.instead, instead) || other.instead == instead)&&(identical(other.torch, torch) || other.torch == torch)&&(identical(other.hidden, hidden) || other.hidden == hidden));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,hint,details,close,instead,torch,hidden);
}

@override
String toString() {
    return 'ScanPrompt(title: $title, hint: $hint, details: $details, close: $close, instead: $instead, torch: $torch, hidden: $hidden)';
}


}

/// @nodoc
abstract mixin class _$ScanPromptCopyWith<$Res> implements $ScanPromptCopyWith<$Res> {
  factory _$ScanPromptCopyWith(_ScanPrompt value, $Res Function(_ScanPrompt) _then) = __$ScanPromptCopyWithImpl;
@override @useResult
$Res call({
 String title, String hint, String details, String close, String instead, String torch, String hidden
});




}
/// @nodoc
class __$ScanPromptCopyWithImpl<$Res>
    implements _$ScanPromptCopyWith<$Res> {
  __$ScanPromptCopyWithImpl(this._self, this._then);

  final _ScanPrompt _self;
  final $Res Function(_ScanPrompt) _then;

/// Create a copy of ScanPrompt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? hint = null,Object? details = null,Object? close = null,Object? instead = null,Object? torch = null,Object? hidden = null,}) {
  return _then(_ScanPrompt(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,hint: null == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String,close: null == close ? _self.close : close // ignore: cast_nullable_to_non_nullable
as String,instead: null == instead ? _self.instead : instead // ignore: cast_nullable_to_non_nullable
as String,torch: null == torch ? _self.torch : torch // ignore: cast_nullable_to_non_nullable
as String,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
