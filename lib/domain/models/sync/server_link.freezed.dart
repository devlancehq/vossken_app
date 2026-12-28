// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'server_link.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServerLink {

 String get url; String get pin;/// Empty if the link has none.
 String get invite;
/// Create a copy of ServerLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerLinkCopyWith<ServerLink> get copyWith => _$ServerLinkCopyWithImpl<ServerLink>(this as ServerLink, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServerLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerLink&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.pin, _this.pin) || other.pin == _this.pin)&&(identical(other.invite, _this.invite) || other.invite == _this.invite));
}


@override
int get hashCode {
  final _this = this as ServerLink;
  return Object.hash(runtimeType,_this.url,_this.pin,_this.invite);
}



}

/// @nodoc
abstract mixin class $ServerLinkCopyWith<$Res>  {
  factory $ServerLinkCopyWith(ServerLink value, $Res Function(ServerLink) _then) = _$ServerLinkCopyWithImpl;
@useResult
$Res call({
 String url, String pin, String invite
});




}
/// @nodoc
class _$ServerLinkCopyWithImpl<$Res>
    implements $ServerLinkCopyWith<$Res> {
  _$ServerLinkCopyWithImpl(this._self, this._then);

  final ServerLink _self;
  final $Res Function(ServerLink) _then;

/// Create a copy of ServerLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? pin = null,Object? invite = null,}) {
  return _then(ServerLink(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,invite: null == invite ? _self.invite : invite // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ServerLink].
extension ServerLinkPatterns on ServerLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServerLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServerLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServerLink value)  $default,){
final _that = this;
switch (_that) {
case _ServerLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServerLink value)?  $default,){
final _that = this;
switch (_that) {
case _ServerLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String pin,  String invite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServerLink() when $default != null:
return $default(_that.url,_that.pin,_that.invite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String pin,  String invite)  $default,) {final _that = this;
switch (_that) {
case _ServerLink():
return $default(_that.url,_that.pin,_that.invite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String pin,  String invite)?  $default,) {final _that = this;
switch (_that) {
case _ServerLink() when $default != null:
return $default(_that.url,_that.pin,_that.invite);case _:
  return null;

}
}

}

/// @nodoc


class _ServerLink extends ServerLink {
  const _ServerLink({required this.url, required this.pin, this.invite = ''}): super._();
  

@override final  String url;
@override final  String pin;
/// Empty if the link has none.
@override@JsonKey() final  String invite;

/// Create a copy of ServerLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServerLinkCopyWith<_ServerLink> get copyWith => __$ServerLinkCopyWithImpl<_ServerLink>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServerLink&&(identical(other.url, url) || other.url == url)&&(identical(other.pin, pin) || other.pin == pin)&&(identical(other.invite, invite) || other.invite == invite));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url,pin,invite);
}



}

/// @nodoc
abstract mixin class _$ServerLinkCopyWith<$Res> implements $ServerLinkCopyWith<$Res> {
  factory _$ServerLinkCopyWith(_ServerLink value, $Res Function(_ServerLink) _then) = __$ServerLinkCopyWithImpl;
@override @useResult
$Res call({
 String url, String pin, String invite
});




}
/// @nodoc
class __$ServerLinkCopyWithImpl<$Res>
    implements _$ServerLinkCopyWith<$Res> {
  __$ServerLinkCopyWithImpl(this._self, this._then);

  final _ServerLink _self;
  final $Res Function(_ServerLink) _then;

/// Create a copy of ServerLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? pin = null,Object? invite = null,}) {
  return _then(_ServerLink(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,invite: null == invite ? _self.invite : invite // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
