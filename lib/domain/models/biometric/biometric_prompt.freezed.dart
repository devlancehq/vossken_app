// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'biometric_prompt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BiometricPrompt {

/// Android only.
 String get title;/// Android only.
 String get subtitle;/// iOS and macOS only.
 String get reason; String get cancel;/// iOS and macOS: the button after a failed attempt. Empty for none.
 String get fallback;
/// Create a copy of BiometricPrompt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BiometricPromptCopyWith<BiometricPrompt> get copyWith => _$BiometricPromptCopyWithImpl<BiometricPrompt>(this as BiometricPrompt, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BiometricPrompt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BiometricPrompt&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.cancel, _this.cancel) || other.cancel == _this.cancel)&&(identical(other.fallback, _this.fallback) || other.fallback == _this.fallback));
}


@override
int get hashCode {
  final _this = this as BiometricPrompt;
  return Object.hash(runtimeType,_this.title,_this.subtitle,_this.reason,_this.cancel,_this.fallback);
}

@override
String toString() {
  final _this = this as BiometricPrompt;
  return 'BiometricPrompt(title: ${_this.title}, subtitle: ${_this.subtitle}, reason: ${_this.reason}, cancel: ${_this.cancel}, fallback: ${_this.fallback})';
}


}

/// @nodoc
abstract mixin class $BiometricPromptCopyWith<$Res>  {
  factory $BiometricPromptCopyWith(BiometricPrompt value, $Res Function(BiometricPrompt) _then) = _$BiometricPromptCopyWithImpl;
@useResult
$Res call({
 String title, String subtitle, String reason, String cancel, String fallback
});




}
/// @nodoc
class _$BiometricPromptCopyWithImpl<$Res>
    implements $BiometricPromptCopyWith<$Res> {
  _$BiometricPromptCopyWithImpl(this._self, this._then);

  final BiometricPrompt _self;
  final $Res Function(BiometricPrompt) _then;

/// Create a copy of BiometricPrompt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? subtitle = null,Object? reason = null,Object? cancel = null,Object? fallback = null,}) {
  return _then(BiometricPrompt(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,cancel: null == cancel ? _self.cancel : cancel // ignore: cast_nullable_to_non_nullable
as String,fallback: null == fallback ? _self.fallback : fallback // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BiometricPrompt].
extension BiometricPromptPatterns on BiometricPrompt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BiometricPrompt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BiometricPrompt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BiometricPrompt value)  $default,){
final _that = this;
switch (_that) {
case _BiometricPrompt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BiometricPrompt value)?  $default,){
final _that = this;
switch (_that) {
case _BiometricPrompt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String subtitle,  String reason,  String cancel,  String fallback)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BiometricPrompt() when $default != null:
return $default(_that.title,_that.subtitle,_that.reason,_that.cancel,_that.fallback);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String subtitle,  String reason,  String cancel,  String fallback)  $default,) {final _that = this;
switch (_that) {
case _BiometricPrompt():
return $default(_that.title,_that.subtitle,_that.reason,_that.cancel,_that.fallback);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String subtitle,  String reason,  String cancel,  String fallback)?  $default,) {final _that = this;
switch (_that) {
case _BiometricPrompt() when $default != null:
return $default(_that.title,_that.subtitle,_that.reason,_that.cancel,_that.fallback);case _:
  return null;

}
}

}

/// @nodoc


class _BiometricPrompt implements BiometricPrompt {
  const _BiometricPrompt({required this.title, required this.subtitle, required this.reason, required this.cancel, this.fallback = ''});
  

/// Android only.
@override final  String title;
/// Android only.
@override final  String subtitle;
/// iOS and macOS only.
@override final  String reason;
@override final  String cancel;
/// iOS and macOS: the button after a failed attempt. Empty for none.
@override@JsonKey() final  String fallback;

/// Create a copy of BiometricPrompt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BiometricPromptCopyWith<_BiometricPrompt> get copyWith => __$BiometricPromptCopyWithImpl<_BiometricPrompt>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BiometricPrompt&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.cancel, cancel) || other.cancel == cancel)&&(identical(other.fallback, fallback) || other.fallback == fallback));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,subtitle,reason,cancel,fallback);
}

@override
String toString() {
    return 'BiometricPrompt(title: $title, subtitle: $subtitle, reason: $reason, cancel: $cancel, fallback: $fallback)';
}


}

/// @nodoc
abstract mixin class _$BiometricPromptCopyWith<$Res> implements $BiometricPromptCopyWith<$Res> {
  factory _$BiometricPromptCopyWith(_BiometricPrompt value, $Res Function(_BiometricPrompt) _then) = __$BiometricPromptCopyWithImpl;
@override @useResult
$Res call({
 String title, String subtitle, String reason, String cancel, String fallback
});




}
/// @nodoc
class __$BiometricPromptCopyWithImpl<$Res>
    implements _$BiometricPromptCopyWith<$Res> {
  __$BiometricPromptCopyWithImpl(this._self, this._then);

  final _BiometricPrompt _self;
  final $Res Function(_BiometricPrompt) _then;

/// Create a copy of BiometricPrompt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? subtitle = null,Object? reason = null,Object? cancel = null,Object? fallback = null,}) {
  return _then(_BiometricPrompt(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,cancel: null == cancel ? _self.cancel : cancel // ignore: cast_nullable_to_non_nullable
as String,fallback: null == fallback ? _self.fallback : fallback // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
