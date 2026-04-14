import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../providers/local_auth.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';
import 'pin_code_verify.dart';
import 'verify_phone_number.dart';
import '/widgets/scaffolds.dart';

class SecuritySettingsPage extends ConsumerWidget {
  const SecuritySettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(t.me.security)),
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
                      final pinCode = await showPinCodeVerify(
                        ref,
                        forUpdate: true,
                      );
                      if (pinCode == null) return;
                      if (!context.mounted) return;
                      context.pushNamed(
                        AppRoute.verifyPhoneNumber.name,
                        queryParameters: {
                          AppRouteQueryParameter.password.name: pinCode,
                        },
                        extra: VerifyPhoneNumberReason
                            .changePinCodeVerifyPhoneNumber,
                      );
                    },
                  ),
                ],
              ),
            ),
            const _ScreenLock(),
          ],
        ),
      ),
    );
  }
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
    // final backgroundLockLatency = ref.watch(backgroundLockLatencyEnumProvider);
    final systemEnabled =
        ref.watch(localAuthSystemEnabledProvider).value ?? false;
    final patternEnabled = ref.watch(localAuthPatternEnabledProvider);
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 4);
    return ListView(
      shrinkWrap: true,
      children: [
        AppListTile(
          horizontalTitleGap: 0,
          leading: Image.asset('assets/local_auth_lock.png'),
          titleText: t.localAuth.self,
        ),
        _boxWrapper(
          child: ListView(
            shrinkWrap: true,
            children: [
              // AppListTile(
              //   titleText: t.pin.authTime.self,
              //   trailingText: backgroundLockLatency.description,
              //   hasDetail: true,
              //   onTap: () {
              //     showAppSheet(
              //       context,
              //       builder: (_) => const BackgroundLockLatencySheet(),
              //     );
              //   },
              // ),
              // _divider,
              ListTile(
                contentPadding: padding,
                title: Column(
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/local_auth_biometric.png'),
                        const SizedBox(width: 8),
                        Text(t.localAuth.system.self),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.localAuth.system.description,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium!.copyWith(color: AppColors.greyBB),
                    ),
                  ],
                ),
                trailing: CupertinoSwitch(
                  value: systemEnabled,
                  onChanged: (bool value) async {
                    await ref
                        .read(localAuthSystemEnabledProvider.notifier)
                        .toggle();
                  },
                ),
              ),
              _divider,
              ListTile(
                contentPadding: padding,
                title: Column(
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/local_auth_pattern.png'),
                        const SizedBox(width: 8),
                        Text(t.localAuth.pattern.self),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.localAuth.pattern.description,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium!.copyWith(color: AppColors.greyBB),
                    ),
                  ],
                ),
                trailing: CupertinoSwitch(
                  value: patternEnabled,
                  onChanged: (bool value) async {
                    await ref
                        .read(localAuthPatternEnabledProvider.notifier)
                        .toggle();
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Widget _boxWrapper({required Widget child}) => BoxWrapper(
  margin: const EdgeInsets.symmetric(horizontal: 16),
  child: child,
);

Widget get _divider =>
    const AppDivider(margin: EdgeInsets.symmetric(horizontal: 16));
