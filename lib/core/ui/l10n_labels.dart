import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/live_requests/domain/live_request.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Arabizi text for a failure. Raw codes never reach the user.
String failureText(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      NetworkFailure() => l10n.networkError,
      UnauthorizedFailure() => l10n.ruleNotOwner,
      StreamFailure() => l10n.liveFailed,
      UnknownFailure() => l10n.liveFailed,
      RuleFailure(:final code) => switch (code) {
        RuleCode.noCheckedItem => l10n.goLiveBlocked,
        RuleCode.itemNotChecked => l10n.ruleItemNotChecked,
        RuleCode.notOwner => l10n.ruleNotOwner,
        RuleCode.notFound => l10n.ruleNotFound,
        RuleCode.liveNotOn => l10n.ruleLiveNotOn,
      },
    };

/// Arabizi label for a category id.
String categoryLabel(AppLocalizations l10n, String category) =>
    switch (category) {
      Categories.clothes => l10n.categoryClothes,
      Categories.shoes => l10n.categoryShoes,
      Categories.beauty => l10n.categoryBeauty,
      Categories.tech => l10n.categoryTech,
      Categories.home => l10n.categoryHome,
      _ => category,
    };

String requestStatusLabel(AppLocalizations l10n, LiveRequestStatus status) =>
    switch (status) {
      LiveRequestStatus.pending => l10n.requestStatusPending,
      LiveRequestStatus.held => l10n.requestStatusHeld,
      LiveRequestStatus.accepted => l10n.requestStatusAccepted,
      LiveRequestStatus.rejected => l10n.requestStatusRejected,
    };
