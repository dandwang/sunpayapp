import 'package:flutter/material.dart';

import '../i18n/strings.g.dart';
import '../models/user.dart';
import '../pages/kyc.dart';
import 'dialogs.dart';
import 'overlays.dart';

Future<bool> checkKycPermission(
  BuildContext context,
  User me,
  UserOperation operation,
  Permissions permission,
) async {
  if (!me.isKYCed) {
    final confirmed = await showAppDialog(
      context: context,
      titleText: t.common.tips,
      contentText: t.tips.noKyc,
      confirmButtonText: t.common.completeNow,
    );
    if ((confirmed ?? false) && context.mounted) {
      showKycAuth(context);
    }
    return false;
  }
  if (me.canOperate(operation, permission)) return true;
  if (me.canOperateIfUpgradingKycLevel(operation, permission)) {
    showKycAuth(context);
  } else {
    await showAppDialog(
      context: context,
      titleText: t.common.tips,
      contentText: t.finance.unavailableFunction,
    );
  }
  return false;
}

bool checkIfUserPermissionReady(User? me, Permissions? permissions) {
  if (me == null) {
    showToast(t.error.common.tryLater);
    return false;
  }
  if (permissions == null) {
    showToast(t.error.common.tryLater);
    return false;
  }
  return true;
}

bool isReady(Object? obj) {
  if (obj == null) {
    showToast(t.error.common.tryLater);
    return false;
  }
  return true;
}
