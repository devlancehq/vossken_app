// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_outcome.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportOutcome {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportOutcome);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ExportOutcome()';
}


}

/// @nodoc
class $ExportOutcomeCopyWith<$Res>  {
$ExportOutcomeCopyWith(ExportOutcome _, $Res Function(ExportOutcome) __);
}


/// Adds pattern-matching-related methods to [ExportOutcome].
extension ExportOutcomePatterns on ExportOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ExportSaved value)?  saved,TResult Function( ExportCancelled value)?  cancelled,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ExportSaved() when saved != null:
return saved(_that);case ExportCancelled() when cancelled != null:
return cancelled(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ExportSaved value)  saved,required TResult Function( ExportCancelled value)  cancelled,}){
final _that = this;
switch (_that) {
case ExportSaved():
return saved(_that);case ExportCancelled():
return cancelled(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ExportSaved value)?  saved,TResult? Function( ExportCancelled value)?  cancelled,}){
final _that = this;
switch (_that) {
case ExportSaved() when saved != null:
return saved(_that);case ExportCancelled() when cancelled != null:
return cancelled(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( ExportResult result)?  saved,TResult Function()?  cancelled,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ExportSaved() when saved != null:
return saved(_that.result);case ExportCancelled() when cancelled != null:
return cancelled();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( ExportResult result)  saved,required TResult Function()  cancelled,}) {final _that = this;
switch (_that) {
case ExportSaved():
return saved(_that.result);case ExportCancelled():
return cancelled();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( ExportResult result)?  saved,TResult? Function()?  cancelled,}) {final _that = this;
switch (_that) {
case ExportSaved() when saved != null:
return saved(_that.result);case ExportCancelled() when cancelled != null:
return cancelled();case _:
  return null;

}
}

}

/// @nodoc


class ExportSaved implements ExportOutcome {
  const ExportSaved(this.result);
  

 final  ExportResult result;

/// Create a copy of ExportOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportSavedCopyWith<ExportSaved> get copyWith => _$ExportSavedCopyWithImpl<ExportSaved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportSaved&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode {
    return Object.hash(runtimeType,result);
}

@override
String toString() {
    return 'ExportOutcome.saved(result: $result)';
}


}

/// @nodoc
abstract mixin class $ExportSavedCopyWith<$Res> implements $ExportOutcomeCopyWith<$Res> {
  factory $ExportSavedCopyWith(ExportSaved value, $Res Function(ExportSaved) _then) = _$ExportSavedCopyWithImpl;
@useResult
$Res call({
 ExportResult result
});


$ExportResultCopyWith<$Res> get result;

}
/// @nodoc
class _$ExportSavedCopyWithImpl<$Res>
    implements $ExportSavedCopyWith<$Res> {
  _$ExportSavedCopyWithImpl(this._self, this._then);

  final ExportSaved _self;
  final $Res Function(ExportSaved) _then;

/// Create a copy of ExportOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? result = null,}) {
  return _then(ExportSaved(
null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ExportResult,
  ));
}

/// Create a copy of ExportOutcome
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExportResultCopyWith<$Res> get result {
  
  return $ExportResultCopyWith<$Res>(_self.result, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}

/// @nodoc


class ExportCancelled implements ExportOutcome {
  const ExportCancelled();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportCancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ExportOutcome.cancelled()';
}


}




// dart format on
