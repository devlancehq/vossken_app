// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'field_value.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FieldValue {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldValue);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $FieldValueCopyWith<$Res>  {
$FieldValueCopyWith(FieldValue _, $Res Function(FieldValue) __);
}


/// Adds pattern-matching-related methods to [FieldValue].
extension FieldValuePatterns on FieldValue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( KeepValue value)?  keep,TResult Function( TextValue value)?  text,TResult Function( KeyValue value)?  key,TResult Function( TotpValue value)?  totp,TResult Function( OtpAuthValue value)?  otpAuth,required TResult orElse(),}){
final _that = this;
switch (_that) {
case KeepValue() when keep != null:
return keep(_that);case TextValue() when text != null:
return text(_that);case KeyValue() when key != null:
return key(_that);case TotpValue() when totp != null:
return totp(_that);case OtpAuthValue() when otpAuth != null:
return otpAuth(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( KeepValue value)  keep,required TResult Function( TextValue value)  text,required TResult Function( KeyValue value)  key,required TResult Function( TotpValue value)  totp,required TResult Function( OtpAuthValue value)  otpAuth,}){
final _that = this;
switch (_that) {
case KeepValue():
return keep(_that);case TextValue():
return text(_that);case KeyValue():
return key(_that);case TotpValue():
return totp(_that);case OtpAuthValue():
return otpAuth(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( KeepValue value)?  keep,TResult? Function( TextValue value)?  text,TResult? Function( KeyValue value)?  key,TResult? Function( TotpValue value)?  totp,TResult? Function( OtpAuthValue value)?  otpAuth,}){
final _that = this;
switch (_that) {
case KeepValue() when keep != null:
return keep(_that);case TextValue() when text != null:
return text(_that);case KeyValue() when key != null:
return key(_that);case TotpValue() when totp != null:
return totp(_that);case OtpAuthValue() when otpAuth != null:
return otpAuth(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  keep,TResult Function( String text)?  text,TResult Function( String value,  KeyEncoding encoding,  String fileName,  Set<FieldPartName> keepParts)?  key,TResult Function( String secret,  TotpAlgorithm algorithm,  int digits,  int period,  String issuer,  String account,  Set<FieldPartName> keepParts)?  totp,TResult Function( String uri)?  otpAuth,required TResult orElse(),}) {final _that = this;
switch (_that) {
case KeepValue() when keep != null:
return keep();case TextValue() when text != null:
return text(_that.text);case KeyValue() when key != null:
return key(_that.value,_that.encoding,_that.fileName,_that.keepParts);case TotpValue() when totp != null:
return totp(_that.secret,_that.algorithm,_that.digits,_that.period,_that.issuer,_that.account,_that.keepParts);case OtpAuthValue() when otpAuth != null:
return otpAuth(_that.uri);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  keep,required TResult Function( String text)  text,required TResult Function( String value,  KeyEncoding encoding,  String fileName,  Set<FieldPartName> keepParts)  key,required TResult Function( String secret,  TotpAlgorithm algorithm,  int digits,  int period,  String issuer,  String account,  Set<FieldPartName> keepParts)  totp,required TResult Function( String uri)  otpAuth,}) {final _that = this;
switch (_that) {
case KeepValue():
return keep();case TextValue():
return text(_that.text);case KeyValue():
return key(_that.value,_that.encoding,_that.fileName,_that.keepParts);case TotpValue():
return totp(_that.secret,_that.algorithm,_that.digits,_that.period,_that.issuer,_that.account,_that.keepParts);case OtpAuthValue():
return otpAuth(_that.uri);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  keep,TResult? Function( String text)?  text,TResult? Function( String value,  KeyEncoding encoding,  String fileName,  Set<FieldPartName> keepParts)?  key,TResult? Function( String secret,  TotpAlgorithm algorithm,  int digits,  int period,  String issuer,  String account,  Set<FieldPartName> keepParts)?  totp,TResult? Function( String uri)?  otpAuth,}) {final _that = this;
switch (_that) {
case KeepValue() when keep != null:
return keep();case TextValue() when text != null:
return text(_that.text);case KeyValue() when key != null:
return key(_that.value,_that.encoding,_that.fileName,_that.keepParts);case TotpValue() when totp != null:
return totp(_that.secret,_that.algorithm,_that.digits,_that.period,_that.issuer,_that.account,_that.keepParts);case OtpAuthValue() when otpAuth != null:
return otpAuth(_that.uri);case _:
  return null;

}
}

}

/// @nodoc


class KeepValue extends FieldValue {
  const KeepValue(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is KeepValue);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class TextValue extends FieldValue {
  const TextValue(this.text): super._();
  

 final  String text;

/// Create a copy of FieldValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TextValueCopyWith<TextValue> get copyWith => _$TextValueCopyWithImpl<TextValue>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TextValue&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}



}

/// @nodoc
abstract mixin class $TextValueCopyWith<$Res> implements $FieldValueCopyWith<$Res> {
  factory $TextValueCopyWith(TextValue value, $Res Function(TextValue) _then) = _$TextValueCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$TextValueCopyWithImpl<$Res>
    implements $TextValueCopyWith<$Res> {
  _$TextValueCopyWithImpl(this._self, this._then);

  final TextValue _self;
  final $Res Function(TextValue) _then;

/// Create a copy of FieldValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(TextValue(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class KeyValue extends FieldValue {
  const KeyValue({this.value = '', this.encoding = KeyEncoding.text, this.fileName = '',  Set<FieldPartName> keepParts = const {}}): _keepParts = keepParts,super._();
  

@JsonKey() final  String value;
@JsonKey() final  KeyEncoding encoding;
/// Empty for a key that isn't from a file.
@JsonKey() final  String fileName;
 final  Set<FieldPartName> _keepParts;
@JsonKey() Set<FieldPartName> get keepParts {
  if (_keepParts is EqualUnmodifiableSetView) return _keepParts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_keepParts);
}


/// Create a copy of FieldValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KeyValueCopyWith<KeyValue> get copyWith => _$KeyValueCopyWithImpl<KeyValue>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is KeyValue&&(identical(other.value, value) || other.value == value)&&(identical(other.encoding, encoding) || other.encoding == encoding)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&const DeepCollectionEquality().equals(other.keepParts, _keepParts));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value,encoding,fileName,const DeepCollectionEquality().hash(_keepParts));
}



}

/// @nodoc
abstract mixin class $KeyValueCopyWith<$Res> implements $FieldValueCopyWith<$Res> {
  factory $KeyValueCopyWith(KeyValue value, $Res Function(KeyValue) _then) = _$KeyValueCopyWithImpl;
@useResult
$Res call({
 String value, KeyEncoding encoding, String fileName, Set<FieldPartName> keepParts
});




}
/// @nodoc
class _$KeyValueCopyWithImpl<$Res>
    implements $KeyValueCopyWith<$Res> {
  _$KeyValueCopyWithImpl(this._self, this._then);

  final KeyValue _self;
  final $Res Function(KeyValue) _then;

/// Create a copy of FieldValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,Object? encoding = null,Object? fileName = null,Object? keepParts = null,}) {
  return _then(KeyValue(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,encoding: null == encoding ? _self.encoding : encoding // ignore: cast_nullable_to_non_nullable
as KeyEncoding,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,keepParts: null == keepParts ? _self._keepParts : keepParts // ignore: cast_nullable_to_non_nullable
as Set<FieldPartName>,
  ));
}


}

/// @nodoc


class TotpValue extends FieldValue {
  const TotpValue({this.secret = '', this.algorithm = TotpAlgorithm.sha1, this.digits = 6, this.period = 30, this.issuer = '', this.account = '',  Set<FieldPartName> keepParts = const {}}): _keepParts = keepParts,super._();
  

@JsonKey() final  String secret;
@JsonKey() final  TotpAlgorithm algorithm;
@JsonKey() final  int digits;
@JsonKey() final  int period;
@JsonKey() final  String issuer;
@JsonKey() final  String account;
 final  Set<FieldPartName> _keepParts;
@JsonKey() Set<FieldPartName> get keepParts {
  if (_keepParts is EqualUnmodifiableSetView) return _keepParts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_keepParts);
}


/// Create a copy of FieldValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TotpValueCopyWith<TotpValue> get copyWith => _$TotpValueCopyWithImpl<TotpValue>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TotpValue&&(identical(other.secret, secret) || other.secret == secret)&&(identical(other.algorithm, algorithm) || other.algorithm == algorithm)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.period, period) || other.period == period)&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.account, account) || other.account == account)&&const DeepCollectionEquality().equals(other.keepParts, _keepParts));
}


@override
int get hashCode {
    return Object.hash(runtimeType,secret,algorithm,digits,period,issuer,account,const DeepCollectionEquality().hash(_keepParts));
}



}

/// @nodoc
abstract mixin class $TotpValueCopyWith<$Res> implements $FieldValueCopyWith<$Res> {
  factory $TotpValueCopyWith(TotpValue value, $Res Function(TotpValue) _then) = _$TotpValueCopyWithImpl;
@useResult
$Res call({
 String secret, TotpAlgorithm algorithm, int digits, int period, String issuer, String account, Set<FieldPartName> keepParts
});




}
/// @nodoc
class _$TotpValueCopyWithImpl<$Res>
    implements $TotpValueCopyWith<$Res> {
  _$TotpValueCopyWithImpl(this._self, this._then);

  final TotpValue _self;
  final $Res Function(TotpValue) _then;

/// Create a copy of FieldValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? secret = null,Object? algorithm = null,Object? digits = null,Object? period = null,Object? issuer = null,Object? account = null,Object? keepParts = null,}) {
  return _then(TotpValue(
secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String,algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as TotpAlgorithm,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as int,issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,keepParts: null == keepParts ? _self._keepParts : keepParts // ignore: cast_nullable_to_non_nullable
as Set<FieldPartName>,
  ));
}


}

/// @nodoc


class OtpAuthValue extends FieldValue {
  const OtpAuthValue(this.uri): super._();
  

 final  String uri;

/// Create a copy of FieldValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OtpAuthValueCopyWith<OtpAuthValue> get copyWith => _$OtpAuthValueCopyWithImpl<OtpAuthValue>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OtpAuthValue&&(identical(other.uri, uri) || other.uri == uri));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uri);
}



}

/// @nodoc
abstract mixin class $OtpAuthValueCopyWith<$Res> implements $FieldValueCopyWith<$Res> {
  factory $OtpAuthValueCopyWith(OtpAuthValue value, $Res Function(OtpAuthValue) _then) = _$OtpAuthValueCopyWithImpl;
@useResult
$Res call({
 String uri
});




}
/// @nodoc
class _$OtpAuthValueCopyWithImpl<$Res>
    implements $OtpAuthValueCopyWith<$Res> {
  _$OtpAuthValueCopyWithImpl(this._self, this._then);

  final OtpAuthValue _self;
  final $Res Function(OtpAuthValue) _then;

/// Create a copy of FieldValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? uri = null,}) {
  return _then(OtpAuthValue(
null == uri ? _self.uri : uri // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
