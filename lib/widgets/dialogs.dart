import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../i18n/strings.g.dart';
import '../models/app_update.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/globals.dart';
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

/// 更新弹窗内容区最大高度占屏比例
const double _kUpdateDialogContentMaxHeightFactor = 0.35;

/// 底部按钮区预留高度，用于内容可滚动至毛玻璃下方
const double _kUpdateDialogButtonAreaHeight = 120;

Future<bool?> showAppUpdateDialog({
  BuildContext? context,
  required AppVersionUpdate appUpdateInfo,
}) async {
  final appUpdate = appUpdateInfo.appUpdate;
  if (appUpdate == null) return null;
  final ctx = context ?? rootNavigatorKey.currentContext;
  if (ctx == null) return null;

  final forced = appUpdateInfo.type == AppUpdateType.must;
  return showDialog<bool>(
    context: ctx,
    barrierDismissible: !forced,
    builder: (BuildContext context) {
      return PopScope(
        canPop: !forced,
        child: Dialog(
          backgroundColor: Colors.transparent,
          alignment: const Alignment(0, -0.3),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 70),
                padding: const EdgeInsets.fromLTRB(20, 70, 20, 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  image: const DecorationImage(
                    image: AssetImage('assets/version_update_bg.png'),
                    fit: BoxFit.fitWidth,
                    alignment: Alignment.topCenter,
                  ),
                ),
                child: Stack(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 80),
                        Text(
                          t.app.newVersionReleased(
                            version: appUpdate.latestVersion,
                          ),
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight:
                                MediaQuery.of(context).size.height *
                                _kUpdateDialogContentMaxHeightFactor,
                          ),
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                bottom: _kUpdateDialogButtonAreaHeight,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      appUpdate.contentInLanguage,
                                      style: const TextStyle(
                                        height: 2,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: ClipRRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: Container(
                            padding: const EdgeInsets.only(top: 16, bottom: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.65),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed: () async {
                                      if (!forced) {
                                        Navigator.of(context).pop();
                                      }
                                      final url = switch (Platform.isIOS) {
                                        true => iosAppStoreURL,
                                        _ => switch(appUpdate.downloadUrl?.isNotEmpty ?? false) {
                                          true => appUpdate.downloadUrl!,
                                          _ => androidMarketURL,
                                        }
                                      };
                                      if (await canLaunchUrlString(url)) {
                                        launchUrlString(url);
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
                        ),
                      ),
                    ),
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
        ),
      );
    },
  );
}
