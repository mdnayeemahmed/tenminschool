// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_board_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeBoardState {

 List<Notice> get notices; String? get expandedId; bool get saving;
/// Create a copy of NoticeBoardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeBoardStateCopyWith<NoticeBoardState> get copyWith => _$NoticeBoardStateCopyWithImpl<NoticeBoardState>(this as NoticeBoardState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeBoardState&&const DeepCollectionEquality().equals(other.notices, notices)&&(identical(other.expandedId, expandedId) || other.expandedId == expandedId)&&(identical(other.saving, saving) || other.saving == saving));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(notices),expandedId,saving);

@override
String toString() {
  return 'NoticeBoardState(notices: $notices, expandedId: $expandedId, saving: $saving)';
}


}

/// @nodoc
abstract mixin class $NoticeBoardStateCopyWith<$Res>  {
  factory $NoticeBoardStateCopyWith(NoticeBoardState value, $Res Function(NoticeBoardState) _then) = _$NoticeBoardStateCopyWithImpl;
@useResult
$Res call({
 List<Notice> notices, String? expandedId, bool saving
});




}
/// @nodoc
class _$NoticeBoardStateCopyWithImpl<$Res>
    implements $NoticeBoardStateCopyWith<$Res> {
  _$NoticeBoardStateCopyWithImpl(this._self, this._then);

  final NoticeBoardState _self;
  final $Res Function(NoticeBoardState) _then;

/// Create a copy of NoticeBoardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notices = null,Object? expandedId = freezed,Object? saving = null,}) {
  return _then(_self.copyWith(
notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeBoardState].
extension NoticeBoardStatePatterns on NoticeBoardState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeBoardState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeBoardState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeBoardState value)  $default,){
final _that = this;
switch (_that) {
case _NoticeBoardState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeBoardState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeBoardState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Notice> notices,  String? expandedId,  bool saving)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeBoardState() when $default != null:
return $default(_that.notices,_that.expandedId,_that.saving);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Notice> notices,  String? expandedId,  bool saving)  $default,) {final _that = this;
switch (_that) {
case _NoticeBoardState():
return $default(_that.notices,_that.expandedId,_that.saving);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Notice> notices,  String? expandedId,  bool saving)?  $default,) {final _that = this;
switch (_that) {
case _NoticeBoardState() when $default != null:
return $default(_that.notices,_that.expandedId,_that.saving);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeBoardState extends NoticeBoardState {
  const _NoticeBoardState({required final  List<Notice> notices, this.expandedId, this.saving = false}): _notices = notices,super._();
  

 final  List<Notice> _notices;
@override List<Notice> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}

@override final  String? expandedId;
@override@JsonKey() final  bool saving;

/// Create a copy of NoticeBoardState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeBoardStateCopyWith<_NoticeBoardState> get copyWith => __$NoticeBoardStateCopyWithImpl<_NoticeBoardState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeBoardState&&const DeepCollectionEquality().equals(other._notices, _notices)&&(identical(other.expandedId, expandedId) || other.expandedId == expandedId)&&(identical(other.saving, saving) || other.saving == saving));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_notices),expandedId,saving);

@override
String toString() {
  return 'NoticeBoardState(notices: $notices, expandedId: $expandedId, saving: $saving)';
}


}

/// @nodoc
abstract mixin class _$NoticeBoardStateCopyWith<$Res> implements $NoticeBoardStateCopyWith<$Res> {
  factory _$NoticeBoardStateCopyWith(_NoticeBoardState value, $Res Function(_NoticeBoardState) _then) = __$NoticeBoardStateCopyWithImpl;
@override @useResult
$Res call({
 List<Notice> notices, String? expandedId, bool saving
});




}
/// @nodoc
class __$NoticeBoardStateCopyWithImpl<$Res>
    implements _$NoticeBoardStateCopyWith<$Res> {
  __$NoticeBoardStateCopyWithImpl(this._self, this._then);

  final _NoticeBoardState _self;
  final $Res Function(_NoticeBoardState) _then;

/// Create a copy of NoticeBoardState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notices = null,Object? expandedId = freezed,Object? saving = null,}) {
  return _then(_NoticeBoardState(
notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
