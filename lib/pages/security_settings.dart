import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../providers/local_auth.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../widgets/sheets.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';
import 'verify_phone_number.dart';

class SecuritySettingsPage extends ConsumerWidget {
  const SecuritySettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(t.me.security)),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            _boxWrapper(
              child: ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  AppListTile(
                    titleText: t.pin.change,
                    hasDetail: true,
                    onTap: () async {
                      context.pushNamed(
                        AppRoute.verifyPhoneNumber.name,
                        extra:
                            VerifyPhoneNumberReason
                                .changePinCodeVerifyPhoneNumber,
                      );
                    },
                  ),
                  _divider,
                  const _ScreenLock(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _boxWrapper({required Widget child}) => BoxWrapper(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
  );

  Widget get _divider =>
      const AppDivider(margin: EdgeInsets.symmetric(horizontal: 16));
}

class _ScreenLock extends ConsumerStatefulWidget {
  const _ScreenLock();

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ScreenLockState();
}

class _ScreenLockState extends ConsumerState<_ScreenLock> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundLockLatency = ref.watch(backgroundLockLatencyEnumProvider);
    final systemEnabled =
        ref.watch(localAuthSystemEnabledProvider).valueOrNull ?? false;
    final patternEnabled = ref.watch(localAuthPatternEnabledProvider);
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 4);
    const dashLine = Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: DottedLine(dashColor: AppColors.dashline),
    );
    // const divider = AppDivider(margin: EdgeInsets.symmetric(horizontal: 16));
    return ListView(
      shrinkWrap: true,
      children: [
        AppListTile(titleText: t.localAuth.self),
        dashLine,
        AppListTile(
          titleText: t.pin.authTime.self,
          trailingText: backgroundLockLatency.description,
          hasDetail: true,
          onTap: () {
            showAppSheet(
              context,
              builder: (_) => const BackgroundLockLatencySheet(),
            );
          },
        ),
        dashLine,
        ListTile(
          contentPadding: padding,
          title: Column(
            children: [
              Row(children: [Text(t.localAuth.system.self)]),
              Row(
                children: [
                  Text(
                    t.localAuth.system.description,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium!.copyWith(color: AppColors.greyBB),
                  ),
                ],
              ),
            ],
          ),
          trailing: CupertinoSwitch(
            value: systemEnabled,
            onChanged: (bool value) async {
              await ref.read(localAuthSystemEnabledProvider.notifier).toggle();
            },
          ),
        ),
        dashLine,
        ListTile(
          contentPadding: padding,
          title: Column(
            children: [
              Row(children: [Text(t.localAuth.pattern.self)]),
              Row(
                children: [
                  Text(
                    t.localAuth.pattern.description,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium!.copyWith(color: AppColors.greyBB),
                  ),
                ],
              ),
            ],
          ),
          trailing: CupertinoSwitch(
            value: patternEnabled,
            onChanged: (bool value) async {
              await ref.read(localAuthPatternEnabledProvider.notifier).toggle();
            },
          ),
        ),
      ],
    );
  }
}
