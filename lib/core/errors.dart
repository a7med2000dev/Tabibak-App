import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/widgets.dart';

import '../data/repositories/auth_repository.dart';
import 'l10n.dart';

// Turns any error into a clear Arabic message (FR-28).
String errorMessage(BuildContext context, Object e) {
  final t = context.t;

  if (e is FirebaseFunctionsException) {
    switch (e.message) {
      case 'slot-taken':
        return t.slotTakenTitle;
      case 'slot-past':
        return t.errSlotPast;
      case 'too-late-to-cancel':
        return t.cancelRule;
      case 'slot-overlap':
        return t.overlapTitle;
      case 'email-in-use':
        return t.emailUsed;
      case 'daily-limit':
        return t.aiDailyLimit;
      case 'ai-not-configured':
        return t.aiNotConfigured;
      case 'account-not-active':
        return t.suspendedTitle;
    }
    if (e.code == 'unavailable' || e.code == 'deadline-exceeded') return t.noInternet;
    return t.genericError;
  }

  switch (authErrorKey(e)) {
    case 'wrongCredentials':
      return t.wrongCredentials;
    case 'emailInUse':
      return t.emailUsed;
    case 'weakPassword':
      return t.passwordRule;
    case 'noInternet':
      return t.noInternet;
    case 'tooManyRequests':
      return t.tooManyRequests;
  }
  return t.genericError;
}
