// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatMessage {

/// From the phone for comments, so a retry is stored once (FE-15).
 String get id; String get liveId; String get authorId;/// Shown name of the author (joined from profiles by the server).
 String get authorName; ChatKind get kind; DateTime get createdAt;/// The text of a comment or a seller message.
 String get body;/// The product of a sale event, and its code as shown (#024).
 String? get itemId; int? get itemCode;/// The bid, or the winning price.
 int? get amountMillimes;/// Hidden by the seller (P3-10): shown only to its author and the
/// seller. The server leaves it out for everyone else.
 bool get hidden;
/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<ChatMessage> get copyWith => _$ChatMessageCopyWithImpl<ChatMessage>(this as ChatMessage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChatMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.authorId, _this.authorId) || other.authorId == _this.authorId)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.itemCode, _this.itemCode) || other.itemCode == _this.itemCode)&&(identical(other.amountMillimes, _this.amountMillimes) || other.amountMillimes == _this.amountMillimes)&&(identical(other.hidden, _this.hidden) || other.hidden == _this.hidden));
}


@override
int get hashCode {
  final _this = this as ChatMessage;
  return Object.hash(runtimeType,_this.id,_this.liveId,_this.authorId,_this.authorName,_this.kind,_this.createdAt,_this.body,_this.itemId,_this.itemCode,_this.amountMillimes,_this.hidden);
}

@override
String toString() {
  final _this = this as ChatMessage;
  return 'ChatMessage(id: ${_this.id}, liveId: ${_this.liveId}, authorId: ${_this.authorId}, authorName: ${_this.authorName}, kind: ${_this.kind}, createdAt: ${_this.createdAt}, body: ${_this.body}, itemId: ${_this.itemId}, itemCode: ${_this.itemCode}, amountMillimes: ${_this.amountMillimes}, hidden: ${_this.hidden})';
}


}

/// @nodoc
abstract mixin class $ChatMessageCopyWith<$Res>  {
  factory $ChatMessageCopyWith(ChatMessage value, $Res Function(ChatMessage) _then) = _$ChatMessageCopyWithImpl;
@useResult
$Res call({
 String id, String liveId, String authorId, String authorName, ChatKind kind, DateTime createdAt, String body, String? itemId, int? itemCode, int? amountMillimes, bool hidden
});




}
/// @nodoc
class _$ChatMessageCopyWithImpl<$Res>
    implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._self, this._then);

  final ChatMessage _self;
  final $Res Function(ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? liveId = null,Object? authorId = null,Object? authorName = null,Object? kind = null,Object? createdAt = null,Object? body = null,Object? itemId = freezed,Object? itemCode = freezed,Object? amountMillimes = freezed,Object? hidden = null,}) {
  return _then(ChatMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChatKind,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String?,itemCode: freezed == itemCode ? _self.itemCode : itemCode // ignore: cast_nullable_to_non_nullable
as int?,amountMillimes: freezed == amountMillimes ? _self.amountMillimes : amountMillimes // ignore: cast_nullable_to_non_nullable
as int?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessage].
extension ChatMessagePatterns on ChatMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessage value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessage value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String liveId,  String authorId,  String authorName,  ChatKind kind,  DateTime createdAt,  String body,  String? itemId,  int? itemCode,  int? amountMillimes,  bool hidden)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.liveId,_that.authorId,_that.authorName,_that.kind,_that.createdAt,_that.body,_that.itemId,_that.itemCode,_that.amountMillimes,_that.hidden);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String liveId,  String authorId,  String authorName,  ChatKind kind,  DateTime createdAt,  String body,  String? itemId,  int? itemCode,  int? amountMillimes,  bool hidden)  $default,) {final _that = this;
switch (_that) {
case _ChatMessage():
return $default(_that.id,_that.liveId,_that.authorId,_that.authorName,_that.kind,_that.createdAt,_that.body,_that.itemId,_that.itemCode,_that.amountMillimes,_that.hidden);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String liveId,  String authorId,  String authorName,  ChatKind kind,  DateTime createdAt,  String body,  String? itemId,  int? itemCode,  int? amountMillimes,  bool hidden)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.liveId,_that.authorId,_that.authorName,_that.kind,_that.createdAt,_that.body,_that.itemId,_that.itemCode,_that.amountMillimes,_that.hidden);case _:
  return null;

}
}

}

/// @nodoc


class _ChatMessage implements ChatMessage {
  const _ChatMessage({required this.id, required this.liveId, required this.authorId, required this.authorName, required this.kind, required this.createdAt, this.body = '', this.itemId, this.itemCode, this.amountMillimes, this.hidden = false});
  

/// From the phone for comments, so a retry is stored once (FE-15).
@override final  String id;
@override final  String liveId;
@override final  String authorId;
/// Shown name of the author (joined from profiles by the server).
@override final  String authorName;
@override final  ChatKind kind;
@override final  DateTime createdAt;
/// The text of a comment or a seller message.
@override@JsonKey() final  String body;
/// The product of a sale event, and its code as shown (#024).
@override final  String? itemId;
@override final  int? itemCode;
/// The bid, or the winning price.
@override final  int? amountMillimes;
/// Hidden by the seller (P3-10): shown only to its author and the
/// seller. The server leaves it out for everyone else.
@override@JsonKey() final  bool hidden;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageCopyWith<_ChatMessage> get copyWith => __$ChatMessageCopyWithImpl<_ChatMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.body, body) || other.body == body)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.itemCode, itemCode) || other.itemCode == itemCode)&&(identical(other.amountMillimes, amountMillimes) || other.amountMillimes == amountMillimes)&&(identical(other.hidden, hidden) || other.hidden == hidden));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,liveId,authorId,authorName,kind,createdAt,body,itemId,itemCode,amountMillimes,hidden);
}

@override
String toString() {
    return 'ChatMessage(id: $id, liveId: $liveId, authorId: $authorId, authorName: $authorName, kind: $kind, createdAt: $createdAt, body: $body, itemId: $itemId, itemCode: $itemCode, amountMillimes: $amountMillimes, hidden: $hidden)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory _$ChatMessageCopyWith(_ChatMessage value, $Res Function(_ChatMessage) _then) = __$ChatMessageCopyWithImpl;
@override @useResult
$Res call({
 String id, String liveId, String authorId, String authorName, ChatKind kind, DateTime createdAt, String body, String? itemId, int? itemCode, int? amountMillimes, bool hidden
});




}
/// @nodoc
class __$ChatMessageCopyWithImpl<$Res>
    implements _$ChatMessageCopyWith<$Res> {
  __$ChatMessageCopyWithImpl(this._self, this._then);

  final _ChatMessage _self;
  final $Res Function(_ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? liveId = null,Object? authorId = null,Object? authorName = null,Object? kind = null,Object? createdAt = null,Object? body = null,Object? itemId = freezed,Object? itemCode = freezed,Object? amountMillimes = freezed,Object? hidden = null,}) {
  return _then(_ChatMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChatKind,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String?,itemCode: freezed == itemCode ? _self.itemCode : itemCode // ignore: cast_nullable_to_non_nullable
as int?,amountMillimes: freezed == amountMillimes ? _self.amountMillimes : amountMillimes // ignore: cast_nullable_to_non_nullable
as int?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$LiveChat {

 List<ChatMessage> get messages; ChatMessage? get pinned; int get reactionCount;/// The latest reactions, newest last, for the floating animation.
 List<ReactionEvent> get recentReactions;
/// Create a copy of LiveChat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveChatCopyWith<LiveChat> get copyWith => _$LiveChatCopyWithImpl<LiveChat>(this as LiveChat, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LiveChat;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveChat&&const DeepCollectionEquality().equals(other.messages, _this.messages)&&(identical(other.pinned, _this.pinned) || other.pinned == _this.pinned)&&(identical(other.reactionCount, _this.reactionCount) || other.reactionCount == _this.reactionCount)&&const DeepCollectionEquality().equals(other.recentReactions, _this.recentReactions));
}


@override
int get hashCode {
  final _this = this as LiveChat;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.messages),_this.pinned,_this.reactionCount,const DeepCollectionEquality().hash(_this.recentReactions));
}

@override
String toString() {
  final _this = this as LiveChat;
  return 'LiveChat(messages: ${_this.messages}, pinned: ${_this.pinned}, reactionCount: ${_this.reactionCount}, recentReactions: ${_this.recentReactions})';
}


}

/// @nodoc
abstract mixin class $LiveChatCopyWith<$Res>  {
  factory $LiveChatCopyWith(LiveChat value, $Res Function(LiveChat) _then) = _$LiveChatCopyWithImpl;
@useResult
$Res call({
 List<ChatMessage> messages, ChatMessage? pinned, int reactionCount, List<ReactionEvent> recentReactions
});


$ChatMessageCopyWith<$Res>? get pinned;

}
/// @nodoc
class _$LiveChatCopyWithImpl<$Res>
    implements $LiveChatCopyWith<$Res> {
  _$LiveChatCopyWithImpl(this._self, this._then);

  final LiveChat _self;
  final $Res Function(LiveChat) _then;

/// Create a copy of LiveChat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messages = null,Object? pinned = freezed,Object? reactionCount = null,Object? recentReactions = null,}) {
  return _then(LiveChat(
messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,pinned: freezed == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as ChatMessage?,reactionCount: null == reactionCount ? _self.reactionCount : reactionCount // ignore: cast_nullable_to_non_nullable
as int,recentReactions: null == recentReactions ? _self.recentReactions : recentReactions // ignore: cast_nullable_to_non_nullable
as List<ReactionEvent>,
  ));
}
/// Create a copy of LiveChat
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<$Res>? get pinned {
    if (_self.pinned == null) {
    return null;
  }

  return $ChatMessageCopyWith<$Res>(_self.pinned!, (value) {
    return _then(_self.copyWith(pinned: value));
  });
}
}


/// Adds pattern-matching-related methods to [LiveChat].
extension LiveChatPatterns on LiveChat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveChat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveChat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveChat value)  $default,){
final _that = this;
switch (_that) {
case _LiveChat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveChat value)?  $default,){
final _that = this;
switch (_that) {
case _LiveChat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ChatMessage> messages,  ChatMessage? pinned,  int reactionCount,  List<ReactionEvent> recentReactions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveChat() when $default != null:
return $default(_that.messages,_that.pinned,_that.reactionCount,_that.recentReactions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ChatMessage> messages,  ChatMessage? pinned,  int reactionCount,  List<ReactionEvent> recentReactions)  $default,) {final _that = this;
switch (_that) {
case _LiveChat():
return $default(_that.messages,_that.pinned,_that.reactionCount,_that.recentReactions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ChatMessage> messages,  ChatMessage? pinned,  int reactionCount,  List<ReactionEvent> recentReactions)?  $default,) {final _that = this;
switch (_that) {
case _LiveChat() when $default != null:
return $default(_that.messages,_that.pinned,_that.reactionCount,_that.recentReactions);case _:
  return null;

}
}

}

/// @nodoc


class _LiveChat implements LiveChat {
  const _LiveChat({ List<ChatMessage> messages = const <ChatMessage>[], this.pinned, this.reactionCount = 0,  List<ReactionEvent> recentReactions = const <ReactionEvent>[]}): _messages = messages,_recentReactions = recentReactions;
  

 final  List<ChatMessage> _messages;
@override@JsonKey() List<ChatMessage> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

@override final  ChatMessage? pinned;
@override@JsonKey() final  int reactionCount;
/// The latest reactions, newest last, for the floating animation.
 final  List<ReactionEvent> _recentReactions;
/// The latest reactions, newest last, for the floating animation.
@override@JsonKey() List<ReactionEvent> get recentReactions {
  if (_recentReactions is EqualUnmodifiableListView) return _recentReactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentReactions);
}


/// Create a copy of LiveChat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveChatCopyWith<_LiveChat> get copyWith => __$LiveChatCopyWithImpl<_LiveChat>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveChat&&const DeepCollectionEquality().equals(other.messages, _messages)&&(identical(other.pinned, pinned) || other.pinned == pinned)&&(identical(other.reactionCount, reactionCount) || other.reactionCount == reactionCount)&&const DeepCollectionEquality().equals(other.recentReactions, _recentReactions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_messages),pinned,reactionCount,const DeepCollectionEquality().hash(_recentReactions));
}

@override
String toString() {
    return 'LiveChat(messages: $messages, pinned: $pinned, reactionCount: $reactionCount, recentReactions: $recentReactions)';
}


}

/// @nodoc
abstract mixin class _$LiveChatCopyWith<$Res> implements $LiveChatCopyWith<$Res> {
  factory _$LiveChatCopyWith(_LiveChat value, $Res Function(_LiveChat) _then) = __$LiveChatCopyWithImpl;
@override @useResult
$Res call({
 List<ChatMessage> messages, ChatMessage? pinned, int reactionCount, List<ReactionEvent> recentReactions
});


@override $ChatMessageCopyWith<$Res>? get pinned;

}
/// @nodoc
class __$LiveChatCopyWithImpl<$Res>
    implements _$LiveChatCopyWith<$Res> {
  __$LiveChatCopyWithImpl(this._self, this._then);

  final _LiveChat _self;
  final $Res Function(_LiveChat) _then;

/// Create a copy of LiveChat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messages = null,Object? pinned = freezed,Object? reactionCount = null,Object? recentReactions = null,}) {
  return _then(_LiveChat(
messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,pinned: freezed == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as ChatMessage?,reactionCount: null == reactionCount ? _self.reactionCount : reactionCount // ignore: cast_nullable_to_non_nullable
as int,recentReactions: null == recentReactions ? _self._recentReactions : recentReactions // ignore: cast_nullable_to_non_nullable
as List<ReactionEvent>,
  ));
}

/// Create a copy of LiveChat
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<$Res>? get pinned {
    if (_self.pinned == null) {
    return null;
  }

  return $ChatMessageCopyWith<$Res>(_self.pinned!, (value) {
    return _then(_self.copyWith(pinned: value));
  });
}
}

/// @nodoc
mixin _$ReactionEvent {

 int get seq; Reaction get reaction;
/// Create a copy of ReactionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReactionEventCopyWith<ReactionEvent> get copyWith => _$ReactionEventCopyWithImpl<ReactionEvent>(this as ReactionEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReactionEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReactionEvent&&(identical(other.seq, _this.seq) || other.seq == _this.seq)&&(identical(other.reaction, _this.reaction) || other.reaction == _this.reaction));
}


@override
int get hashCode {
  final _this = this as ReactionEvent;
  return Object.hash(runtimeType,_this.seq,_this.reaction);
}

@override
String toString() {
  final _this = this as ReactionEvent;
  return 'ReactionEvent(seq: ${_this.seq}, reaction: ${_this.reaction})';
}


}

/// @nodoc
abstract mixin class $ReactionEventCopyWith<$Res>  {
  factory $ReactionEventCopyWith(ReactionEvent value, $Res Function(ReactionEvent) _then) = _$ReactionEventCopyWithImpl;
@useResult
$Res call({
 int seq, Reaction reaction
});




}
/// @nodoc
class _$ReactionEventCopyWithImpl<$Res>
    implements $ReactionEventCopyWith<$Res> {
  _$ReactionEventCopyWithImpl(this._self, this._then);

  final ReactionEvent _self;
  final $Res Function(ReactionEvent) _then;

/// Create a copy of ReactionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seq = null,Object? reaction = null,}) {
  return _then(ReactionEvent(
seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,reaction: null == reaction ? _self.reaction : reaction // ignore: cast_nullable_to_non_nullable
as Reaction,
  ));
}

}


/// Adds pattern-matching-related methods to [ReactionEvent].
extension ReactionEventPatterns on ReactionEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReactionEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReactionEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReactionEvent value)  $default,){
final _that = this;
switch (_that) {
case _ReactionEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReactionEvent value)?  $default,){
final _that = this;
switch (_that) {
case _ReactionEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int seq,  Reaction reaction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReactionEvent() when $default != null:
return $default(_that.seq,_that.reaction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int seq,  Reaction reaction)  $default,) {final _that = this;
switch (_that) {
case _ReactionEvent():
return $default(_that.seq,_that.reaction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int seq,  Reaction reaction)?  $default,) {final _that = this;
switch (_that) {
case _ReactionEvent() when $default != null:
return $default(_that.seq,_that.reaction);case _:
  return null;

}
}

}

/// @nodoc


class _ReactionEvent implements ReactionEvent {
  const _ReactionEvent({required this.seq, required this.reaction});
  

@override final  int seq;
@override final  Reaction reaction;

/// Create a copy of ReactionEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReactionEventCopyWith<_ReactionEvent> get copyWith => __$ReactionEventCopyWithImpl<_ReactionEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReactionEvent&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.reaction, reaction) || other.reaction == reaction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,seq,reaction);
}

@override
String toString() {
    return 'ReactionEvent(seq: $seq, reaction: $reaction)';
}


}

/// @nodoc
abstract mixin class _$ReactionEventCopyWith<$Res> implements $ReactionEventCopyWith<$Res> {
  factory _$ReactionEventCopyWith(_ReactionEvent value, $Res Function(_ReactionEvent) _then) = __$ReactionEventCopyWithImpl;
@override @useResult
$Res call({
 int seq, Reaction reaction
});




}
/// @nodoc
class __$ReactionEventCopyWithImpl<$Res>
    implements _$ReactionEventCopyWith<$Res> {
  __$ReactionEventCopyWithImpl(this._self, this._then);

  final _ReactionEvent _self;
  final $Res Function(_ReactionEvent) _then;

/// Create a copy of ReactionEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seq = null,Object? reaction = null,}) {
  return _then(_ReactionEvent(
seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,reaction: null == reaction ? _self.reaction : reaction // ignore: cast_nullable_to_non_nullable
as Reaction,
  ));
}


}

// dart format on
