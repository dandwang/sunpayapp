import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lanton/i18n/strings.g.dart';
import 'package:lanton/models/app_update.dart';
import 'package:lanton/utils/colors.dart';
import 'package:lanton/utils/constants.dart';
import 'package:lanton/utils/globals.dart';
import 'package:url_launcher/url_launcher_string.dart';

import 'text.dart';

class DialogTitle extends StatelessWidget {
  final String title;
  final bool closable;
  const DialogTitle({super.key, required this.title, this.closable = true});

  @override
  Widget build(BuildContext context) {
    const iconSize = 16.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        const IconButton(onPressed: null, icon: SizedBox(width: iconSize)),
        AppText(title, size: AppFontSize.large, weight: AppFontWeight.semiBold),
        if (closable)
          IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.close, size: iconSize),
          )
        else
          const IconButton(onPressed: null, icon: SizedBox(width: iconSize)),
      ],
    );
  }
}

Future<bool?> showAppUpdateDialog({
  BuildContext? context,
  required AppVersionUpdate appUpdateInfo,
}) async {
  final appUpdate = appUpdateInfo.appUpdate!;
  final forced = appUpdateInfo.type == AppUpdateType.must;
  return showDialog<bool>(
    context: context ?? rootNavigatorKey.currentContext!,
    barrierDismissible: !forced,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        alignment: const Alignment(0, -0.3),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 70),
              padding: forced
                  ? const EdgeInsets.fromLTRB(20, 70, 20, 20)
                  : const EdgeInsets.fromLTRB(20, 70, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                image: const DecorationImage(
                  image: AssetImage('assets/version_update_bg.png'),
                  fit: BoxFit.fitWidth,
                  alignment: Alignment.topCenter,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 80),
                  Text(
                    t.app.newVersionReleased(version: appUpdate.latestVersion),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  for (final item in [appUpdate.contentInLanguage])
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item,
                            style: const TextStyle(
                              height: 2,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(context).pop(true);
                        if (Platform.isIOS) {
                          launchUrlString(iosAppStoreURL);
                        } else {
                          if (appUpdate.downloadUrl?.isNotEmpty ?? false) {
                            launchUrlString(appUpdate.downloadUrl!);
                          } else {
                            launchUrlString(androidMarketURL);
                          }
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(t.app.updateNow),
                    ),
                  ),
                  if (!forced) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(false);
                        },
                        child: Text(
                          t.app.updateLater,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: SvgPicture.asset(
                'assets/version_update_top.svg',
                height: 149,
                width: 190,
              ),
            ),
          ],
        ),
      );
    },
  );
}
