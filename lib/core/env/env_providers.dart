import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/core/env/app_env.dart';

part 'env_providers.g.dart';

/// Overridden in tests; defaults to the `--dart-define` values.
@Riverpod(keepAlive: true)
AppEnv appEnv(Ref ref) => AppEnv.fromDefines();
