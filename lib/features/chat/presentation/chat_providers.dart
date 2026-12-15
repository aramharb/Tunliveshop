import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';

part 'chat_providers.g.dart';

/// A live's chat lines, pinned message and reactions, live.
@riverpod
Stream<LiveChat> liveChat(Ref ref, String liveId) =>
    ref.watch(chatRepositoryProvider).watchChat(liveId);
