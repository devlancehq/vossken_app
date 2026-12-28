// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'password_options.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PasswordOptions {

 GeneratorMode get mode; int get length; bool get lower; bool get upper; bool get digits; bool get symbols; bool get noLookAlikes; int get words; bool get capitalize; bool get addNumber; bool get hyphens;
/// Create a copy of PasswordOptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasswordOptionsCopyWith<PasswordOptions> get copyWith => _$PasswordOptionsCopyWithImpl<PasswordOptions>(this as PasswordOptions, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PasswordOptions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordOptions&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.length, _this.length) || other.length == _this.length)&&(identical(other.lower, _this.lower) || other.lower == _this.lower)&&(identical(other.upper, _this.upper) || other.upper == _this.upper)&&(identical(other.digits, _this.digits) || other.digits == _this.digits)&&(identical(other.symbols, _this.symbols) || other.symbols == _this.symbols)&&(identical(other.noLookAlikes, _this.noLookAlikes) || other.noLookAlikes == _this.noLookAlikes)&&(identical(other.words, _this.words) || other.words == _this.words)&&(identical(other.capitalize, _this.capitalize) || other.capitalize == _this.capitalize)&&(identical(other.addNumber, _this.addNumber) || other.addNumber == _this.addNumber)&&(identical(other.hyphens, _this.hyphens) || other.hyphens == _this.hyphens));
}


@override
int get hashCode {
  final _this = this as PasswordOptions;
  return Object.hash(runtimeType,_this.mode,_this.length,_this.lower,_this.upper,_this.digits,_this.symbols,_this.noLookAlikes,_this.words,_this.capitalize,_this.addNumber,_this.hyphens);
}

@override
String toString() {
  final _this = this as PasswordOptions;
  return 'PasswordOptions(mode: ${_this.mode}, length: ${_this.length}, lower: ${_this.lower}, upper: ${_this.upper}, digits: ${_this.digits}, symbols: ${_this.symbols}, noLookAlikes: ${_this.noLookAlikes}, words: ${_this.words}, capitalize: ${_this.capitalize}, addNumber: ${_this.addNumber}, hyphens: ${_this.hyphens})';
}


}

/// @nodoc
abstract mixin class $PasswordOptionsCopyWith<$Res>  {
  factory $PasswordOptionsCopyWith(PasswordOptions value, $Res Function(PasswordOptions) _then) = _$PasswordOptionsCopyWithImpl;
@useResult
$Res call({
 GeneratorMode mode, int length, bool lower, bool upper, bool digits, bool symbols, bool noLookAlikes, int words, bool capitalize, bool addNumber, bool hyphens
});




}
/// @nodoc
class _$PasswordOptionsCopyWithImpl<$Res>
    implements $PasswordOptionsCopyWith<$Res> {
  _$PasswordOptionsCopyWithImpl(this._self, this._then);

  final PasswordOptions _self;
  final $Res Function(PasswordOptions) _then;

/// Create a copy of PasswordOptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? length = null,Object? lower = null,Object? upper = null,Object? digits = null,Object? symbols = null,Object? noLookAlikes = null,Object? words = null,Object? capitalize = null,Object? addNumber = null,Object? hyphens = null,}) {
  return _then(PasswordOptions(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GeneratorMode,length: null == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as int,lower: null == lower ? _self.lower : lower // ignore: cast_nullable_to_non_nullable
as bool,upper: null == upper ? _self.upper : upper // ignore: cast_nullable_to_non_nullable
as bool,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as bool,symbols: null == symbols ? _self.symbols : symbols // ignore: cast_nullable_to_non_nullable
as bool,noLookAlikes: null == noLookAlikes ? _self.noLookAlikes : noLookAlikes // ignore: cast_nullable_to_non_nullable
as bool,words: null == words ? _self.words : words // ignore: cast_nullable_to_non_nullable
as int,capitalize: null == capitalize ? _self.capitalize : capitalize // ignore: cast_nullable_to_non_nullable
as bool,addNumber: null == addNumber ? _self.addNumber : addNumber // ignore: cast_nullable_to_non_nullable
as bool,hyphens: null == hyphens ? _self.hyphens : hyphens // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PasswordOptions].
extension PasswordOptionsPatterns on PasswordOptions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PasswordOptions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PasswordOptions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PasswordOptions value)  $default,){
final _that = this;
switch (_that) {
case _PasswordOptions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PasswordOptions value)?  $default,){
final _that = this;
switch (_that) {
case _PasswordOptions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GeneratorMode mode,  int length,  bool lower,  bool upper,  bool digits,  bool symbols,  bool noLookAlikes,  int words,  bool capitalize,  bool addNumber,  bool hyphens)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PasswordOptions() when $default != null:
return $default(_that.mode,_that.length,_that.lower,_that.upper,_that.digits,_that.symbols,_that.noLookAlikes,_that.words,_that.capitalize,_that.addNumber,_that.hyphens);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GeneratorMode mode,  int length,  bool lower,  bool upper,  bool digits,  bool symbols,  bool noLookAlikes,  int words,  bool capitalize,  bool addNumber,  bool hyphens)  $default,) {final _that = this;
switch (_that) {
case _PasswordOptions():
return $default(_that.mode,_that.length,_that.lower,_that.upper,_that.digits,_that.symbols,_that.noLookAlikes,_that.words,_that.capitalize,_that.addNumber,_that.hyphens);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GeneratorMode mode,  int length,  bool lower,  bool upper,  bool digits,  bool symbols,  bool noLookAlikes,  int words,  bool capitalize,  bool addNumber,  bool hyphens)?  $default,) {final _that = this;
switch (_that) {
case _PasswordOptions() when $default != null:
return $default(_that.mode,_that.length,_that.lower,_that.upper,_that.digits,_that.symbols,_that.noLookAlikes,_that.words,_that.capitalize,_that.addNumber,_that.hyphens);case _:
  return null;

}
}

}

/// @nodoc


class _PasswordOptions extends PasswordOptions {
  const _PasswordOptions({this.mode = GeneratorMode.random, this.length = 20, this.lower = true, this.upper = true, this.digits = true, this.symbols = true, this.noLookAlikes = false, this.words = 5, this.capitalize = true, this.addNumber = true, this.hyphens = true}): super._();
  

@override@JsonKey() final  GeneratorMode mode;
@override@JsonKey() final  int length;
@override@JsonKey() final  bool lower;
@override@JsonKey() final  bool upper;
@override@JsonKey() final  bool digits;
@override@JsonKey() final  bool symbols;
@override@JsonKey() final  bool noLookAlikes;
@override@JsonKey() final  int words;
@override@JsonKey() final  bool capitalize;
@override@JsonKey() final  bool addNumber;
@override@JsonKey() final  bool hyphens;

/// Create a copy of PasswordOptions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PasswordOptionsCopyWith<_PasswordOptions> get copyWith => __$PasswordOptionsCopyWithImpl<_PasswordOptions>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordOptions&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.length, length) || other.length == length)&&(identical(other.lower, lower) || other.lower == lower)&&(identical(other.upper, upper) || other.upper == upper)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.symbols, symbols) || other.symbols == symbols)&&(identical(other.noLookAlikes, noLookAlikes) || other.noLookAlikes == noLookAlikes)&&(identical(other.words, words) || other.words == words)&&(identical(other.capitalize, capitalize) || other.capitalize == capitalize)&&(identical(other.addNumber, addNumber) || other.addNumber == addNumber)&&(identical(other.hyphens, hyphens) || other.hyphens == hyphens));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,length,lower,upper,digits,symbols,noLookAlikes,words,capitalize,addNumber,hyphens);
}

@override
String toString() {
    return 'PasswordOptions(mode: $mode, length: $length, lower: $lower, upper: $upper, digits: $digits, symbols: $symbols, noLookAlikes: $noLookAlikes, words: $words, capitalize: $capitalize, addNumber: $addNumber, hyphens: $hyphens)';
}


}

/// @nodoc
abstract mixin class _$PasswordOptionsCopyWith<$Res> implements $PasswordOptionsCopyWith<$Res> {
  factory _$PasswordOptionsCopyWith(_PasswordOptions value, $Res Function(_PasswordOptions) _then) = __$PasswordOptionsCopyWithImpl;
@override @useResult
$Res call({
 GeneratorMode mode, int length, bool lower, bool upper, bool digits, bool symbols, bool noLookAlikes, int words, bool capitalize, bool addNumber, bool hyphens
});




}
/// @nodoc
class __$PasswordOptionsCopyWithImpl<$Res>
    implements _$PasswordOptionsCopyWith<$Res> {
  __$PasswordOptionsCopyWithImpl(this._self, this._then);

  final _PasswordOptions _self;
  final $Res Function(_PasswordOptions) _then;

/// Create a copy of PasswordOptions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? length = null,Object? lower = null,Object? upper = null,Object? digits = null,Object? symbols = null,Object? noLookAlikes = null,Object? words = null,Object? capitalize = null,Object? addNumber = null,Object? hyphens = null,}) {
  return _then(_PasswordOptions(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GeneratorMode,length: null == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as int,lower: null == lower ? _self.lower : lower // ignore: cast_nullable_to_non_nullable
as bool,upper: null == upper ? _self.upper : upper // ignore: cast_nullable_to_non_nullable
as bool,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as bool,symbols: null == symbols ? _self.symbols : symbols // ignore: cast_nullable_to_non_nullable
as bool,noLookAlikes: null == noLookAlikes ? _self.noLookAlikes : noLookAlikes // ignore: cast_nullable_to_non_nullable
as bool,words: null == words ? _self.words : words // ignore: cast_nullable_to_non_nullable
as int,capitalize: null == capitalize ? _self.capitalize : capitalize // ignore: cast_nullable_to_non_nullable
as bool,addNumber: null == addNumber ? _self.addNumber : addNumber // ignore: cast_nullable_to_non_nullable
as bool,hyphens: null == hyphens ? _self.hyphens : hyphens // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
