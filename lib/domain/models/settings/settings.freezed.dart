// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Settings {

 AppThemeMode get themeMode; ItemSort get itemSort; PasswordOptions get generator;/// Protects the whole app from screen capture. Screens that show a secret
/// are always protected.
 bool get blockScreenshots; AutoLock get autoLock;/// Only used on iOS.
 ClipboardExpiry get clipboardExpiry;/// Whether the system gets a list of the vault's websites and usernames, to
/// suggest accounts. Only used on iOS and macOS. The AutoFill extension
/// reads it too.
 bool get suggestAccounts;/// When a backup was last exported here, in UTC.
 DateTime? get lastBackup;
/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsCopyWith<Settings> get copyWith => _$SettingsCopyWithImpl<Settings>(this as Settings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Settings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Settings&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode)&&(identical(other.itemSort, _this.itemSort) || other.itemSort == _this.itemSort)&&(identical(other.generator, _this.generator) || other.generator == _this.generator)&&(identical(other.blockScreenshots, _this.blockScreenshots) || other.blockScreenshots == _this.blockScreenshots)&&(identical(other.autoLock, _this.autoLock) || other.autoLock == _this.autoLock)&&(identical(other.clipboardExpiry, _this.clipboardExpiry) || other.clipboardExpiry == _this.clipboardExpiry)&&(identical(other.suggestAccounts, _this.suggestAccounts) || other.suggestAccounts == _this.suggestAccounts)&&(identical(other.lastBackup, _this.lastBackup) || other.lastBackup == _this.lastBackup));
}


@override
int get hashCode {
  final _this = this as Settings;
  return Object.hash(runtimeType,_this.themeMode,_this.itemSort,_this.generator,_this.blockScreenshots,_this.autoLock,_this.clipboardExpiry,_this.suggestAccounts,_this.lastBackup);
}

@override
String toString() {
  final _this = this as Settings;
  return 'Settings(themeMode: ${_this.themeMode}, itemSort: ${_this.itemSort}, generator: ${_this.generator}, blockScreenshots: ${_this.blockScreenshots}, autoLock: ${_this.autoLock}, clipboardExpiry: ${_this.clipboardExpiry}, suggestAccounts: ${_this.suggestAccounts}, lastBackup: ${_this.lastBackup})';
}


}

/// @nodoc
abstract mixin class $SettingsCopyWith<$Res>  {
  factory $SettingsCopyWith(Settings value, $Res Function(Settings) _then) = _$SettingsCopyWithImpl;
@useResult
$Res call({
 AppThemeMode themeMode, ItemSort itemSort, PasswordOptions generator, bool blockScreenshots, AutoLock autoLock, ClipboardExpiry clipboardExpiry, bool suggestAccounts, DateTime? lastBackup
});


$PasswordOptionsCopyWith<$Res> get generator;

}
/// @nodoc
class _$SettingsCopyWithImpl<$Res>
    implements $SettingsCopyWith<$Res> {
  _$SettingsCopyWithImpl(this._self, this._then);

  final Settings _self;
  final $Res Function(Settings) _then;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? themeMode = null,Object? itemSort = null,Object? generator = null,Object? blockScreenshots = null,Object? autoLock = null,Object? clipboardExpiry = null,Object? suggestAccounts = null,Object? lastBackup = freezed,}) {
  return _then(Settings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as AppThemeMode,itemSort: null == itemSort ? _self.itemSort : itemSort // ignore: cast_nullable_to_non_nullable
as ItemSort,generator: null == generator ? _self.generator : generator // ignore: cast_nullable_to_non_nullable
as PasswordOptions,blockScreenshots: null == blockScreenshots ? _self.blockScreenshots : blockScreenshots // ignore: cast_nullable_to_non_nullable
as bool,autoLock: null == autoLock ? _self.autoLock : autoLock // ignore: cast_nullable_to_non_nullable
as AutoLock,clipboardExpiry: null == clipboardExpiry ? _self.clipboardExpiry : clipboardExpiry // ignore: cast_nullable_to_non_nullable
as ClipboardExpiry,suggestAccounts: null == suggestAccounts ? _self.suggestAccounts : suggestAccounts // ignore: cast_nullable_to_non_nullable
as bool,lastBackup: freezed == lastBackup ? _self.lastBackup : lastBackup // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PasswordOptionsCopyWith<$Res> get generator {
  
  return $PasswordOptionsCopyWith<$Res>(_self.generator, (value) {
    return _then(_self.copyWith(generator: value));
  });
}
}


/// Adds pattern-matching-related methods to [Settings].
extension SettingsPatterns on Settings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Settings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Settings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Settings value)  $default,){
final _that = this;
switch (_that) {
case _Settings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Settings value)?  $default,){
final _that = this;
switch (_that) {
case _Settings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppThemeMode themeMode,  ItemSort itemSort,  PasswordOptions generator,  bool blockScreenshots,  AutoLock autoLock,  ClipboardExpiry clipboardExpiry,  bool suggestAccounts,  DateTime? lastBackup)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that.themeMode,_that.itemSort,_that.generator,_that.blockScreenshots,_that.autoLock,_that.clipboardExpiry,_that.suggestAccounts,_that.lastBackup);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppThemeMode themeMode,  ItemSort itemSort,  PasswordOptions generator,  bool blockScreenshots,  AutoLock autoLock,  ClipboardExpiry clipboardExpiry,  bool suggestAccounts,  DateTime? lastBackup)  $default,) {final _that = this;
switch (_that) {
case _Settings():
return $default(_that.themeMode,_that.itemSort,_that.generator,_that.blockScreenshots,_that.autoLock,_that.clipboardExpiry,_that.suggestAccounts,_that.lastBackup);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppThemeMode themeMode,  ItemSort itemSort,  PasswordOptions generator,  bool blockScreenshots,  AutoLock autoLock,  ClipboardExpiry clipboardExpiry,  bool suggestAccounts,  DateTime? lastBackup)?  $default,) {final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that.themeMode,_that.itemSort,_that.generator,_that.blockScreenshots,_that.autoLock,_that.clipboardExpiry,_that.suggestAccounts,_that.lastBackup);case _:
  return null;

}
}

}

/// @nodoc


class _Settings implements Settings {
  const _Settings({this.themeMode = AppThemeMode.system, this.itemSort = ItemSort.name, this.generator = const PasswordOptions(), this.blockScreenshots = true, this.autoLock = AutoLock.fiveMinutes, this.clipboardExpiry = ClipboardExpiry.thirtySeconds, this.suggestAccounts = false, this.lastBackup});
  

@override@JsonKey() final  AppThemeMode themeMode;
@override@JsonKey() final  ItemSort itemSort;
@override@JsonKey() final  PasswordOptions generator;
/// Protects the whole app from screen capture. Screens that show a secret
/// are always protected.
@override@JsonKey() final  bool blockScreenshots;
@override@JsonKey() final  AutoLock autoLock;
/// Only used on iOS.
@override@JsonKey() final  ClipboardExpiry clipboardExpiry;
/// Whether the system gets a list of the vault's websites and usernames, to
/// suggest accounts. Only used on iOS and macOS. The AutoFill extension
/// reads it too.
@override@JsonKey() final  bool suggestAccounts;
/// When a backup was last exported here, in UTC.
@override final  DateTime? lastBackup;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingsCopyWith<_Settings> get copyWith => __$SettingsCopyWithImpl<_Settings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settings&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.itemSort, itemSort) || other.itemSort == itemSort)&&(identical(other.generator, generator) || other.generator == generator)&&(identical(other.blockScreenshots, blockScreenshots) || other.blockScreenshots == blockScreenshots)&&(identical(other.autoLock, autoLock) || other.autoLock == autoLock)&&(identical(other.clipboardExpiry, clipboardExpiry) || other.clipboardExpiry == clipboardExpiry)&&(identical(other.suggestAccounts, suggestAccounts) || other.suggestAccounts == suggestAccounts)&&(identical(other.lastBackup, lastBackup) || other.lastBackup == lastBackup));
}


@override
int get hashCode {
    return Object.hash(runtimeType,themeMode,itemSort,generator,blockScreenshots,autoLock,clipboardExpiry,suggestAccounts,lastBackup);
}

@override
String toString() {
    return 'Settings(themeMode: $themeMode, itemSort: $itemSort, generator: $generator, blockScreenshots: $blockScreenshots, autoLock: $autoLock, clipboardExpiry: $clipboardExpiry, suggestAccounts: $suggestAccounts, lastBackup: $lastBackup)';
}


}

/// @nodoc
abstract mixin class _$SettingsCopyWith<$Res> implements $SettingsCopyWith<$Res> {
  factory _$SettingsCopyWith(_Settings value, $Res Function(_Settings) _then) = __$SettingsCopyWithImpl;
@override @useResult
$Res call({
 AppThemeMode themeMode, ItemSort itemSort, PasswordOptions generator, bool blockScreenshots, AutoLock autoLock, ClipboardExpiry clipboardExpiry, bool suggestAccounts, DateTime? lastBackup
});


@override $PasswordOptionsCopyWith<$Res> get generator;

}
/// @nodoc
class __$SettingsCopyWithImpl<$Res>
    implements _$SettingsCopyWith<$Res> {
  __$SettingsCopyWithImpl(this._self, this._then);

  final _Settings _self;
  final $Res Function(_Settings) _then;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? themeMode = null,Object? itemSort = null,Object? generator = null,Object? blockScreenshots = null,Object? autoLock = null,Object? clipboardExpiry = null,Object? suggestAccounts = null,Object? lastBackup = freezed,}) {
  return _then(_Settings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as AppThemeMode,itemSort: null == itemSort ? _self.itemSort : itemSort // ignore: cast_nullable_to_non_nullable
as ItemSort,generator: null == generator ? _self.generator : generator // ignore: cast_nullable_to_non_nullable
as PasswordOptions,blockScreenshots: null == blockScreenshots ? _self.blockScreenshots : blockScreenshots // ignore: cast_nullable_to_non_nullable
as bool,autoLock: null == autoLock ? _self.autoLock : autoLock // ignore: cast_nullable_to_non_nullable
as AutoLock,clipboardExpiry: null == clipboardExpiry ? _self.clipboardExpiry : clipboardExpiry // ignore: cast_nullable_to_non_nullable
as ClipboardExpiry,suggestAccounts: null == suggestAccounts ? _self.suggestAccounts : suggestAccounts // ignore: cast_nullable_to_non_nullable
as bool,lastBackup: freezed == lastBackup ? _self.lastBackup : lastBackup // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PasswordOptionsCopyWith<$Res> get generator {
  
  return $PasswordOptionsCopyWith<$Res>(_self.generator, (value) {
    return _then(_self.copyWith(generator: value));
  });
}
}

// dart format on
