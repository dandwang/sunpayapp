import 'package:flutter/material.dart';

import '../i18n/strings.g.dart';
import '../models/user.dart';
import '../pages/kyc.dart';
import 'dialogs.dart';

Future<bool> checkKycPermission(
  BuildContext context,
  Permissions permission,
  User me,
  UserOperation operation,
) async {
  if (me.canOperate(operation, permission)) {
    return true;
  }
  if (me.canOperateIfUpgradingKycLevel(operation, permission)) {
    final confirmed = await showAppDialog(
      context: context,
      titleText: t.common.tips,
      contentText: t.kyc.hintText,
    );
    if (confirmed ?? false) {
      showKycAuth(context);
    }
  } else {
    await showAppDialog(
      context: context,
      titleText: t.common.tips,
      contentText: t.finance.unavailableFunction,
    );
  }
  return false;
}
