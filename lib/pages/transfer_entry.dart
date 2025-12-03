import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../models/user.dart';
import '../providers/apis.dart';
import '../providers/me.dart';
import '../utils/colors.dart';
import '../utils/permissions.dart';
import '../utils/routes.dart';

class TransferEntryPage extends ConsumerStatefulWidget {
  const TransferEntryPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _TransferEntryPageState();
}

class _TransferEntryPageState extends ConsumerState<TransferEntryPage> {
  @override
  void initState() {
    super.initState();
    Future(() {
      ref
        ..invalidate(apiGetPermissionsProvider)
        ..read(meProvider.notifier).reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(meProvider).value;
    final permissions = ref.watch(apiGetPermissionsProvider).value;
    bool showBakongWallet = switch (permissions) {
      != null => switch (me) {
        != null => permissions.kycPermissions[me.kycLevel].transferBakongWallet,
        _ => false,
      },
      _ => false,
    };
    return Scaffold(
      backgroundColor: AppColors.greyF5,
      appBar: AppBar(
        title: Text(t.transfer.self),
        backgroundColor: AppColors.greyF5,
      ),
      body: Column(
        spacing: 10,
        children: [
          _Tile(
            assetName: 'transfer_lanton.png',
            title: t.transfer.appAccount,
            subtitle: t.transfer.toOthers,
            onTap: () async {
              final isReady = checkIfUserPermissionReady(me, permissions);
              if (!isReady) return;
              final passed = await checkKycPermission(
                context,
                me!,
                UserOperation.transfer,
                permissions!,
              );
              if (!passed) return;
              if (!context.mounted) return;
              context.pushNamed(AppRoute.transfer2Lantonpay.name);
            },
          ),
          _Tile(
            assetName: 'transfer_bakong.png',
            title: t.transfer.bakongBank,
            subtitle: t.transfer.toBakongBank,
            onTap: () async {
              final isReady = checkIfUserPermissionReady(me, permissions);
              if (!isReady) return;
              final passed = await checkKycPermission(
                context,
                me!,
                UserOperation.transferBakongBank,
                permissions!,
              );
              if (!passed) return;
              if (!context.mounted) return;
              context.pushNamed(AppRoute.transfer2BakongBank.name);
            },
          ),
          if (showBakongWallet)
            _Tile(
              assetName: 'transfer_bakong.png',
              title: t.transfer.bakongWallet,
              subtitle: t.transfer.toBakongWallet,
              onTap: () async {
                final isReady = checkIfUserPermissionReady(me, permissions);
                if (!isReady) return;
                final passed = await checkKycPermission(
                  context,
                  me!,
                  UserOperation.transferBakongWallet,
                  permissions!,
                );
                if (!passed) return;
                if (!context.mounted) return;
                context.pushNamed(AppRoute.transfer2BakongWallet.name);
              },
            ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.assetName,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final String assetName;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    Widget child = ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 72,
      leading: Image.asset('assets/$assetName'),
      title: Text(title, style: textTheme.bodyLarge),
      subtitle: Text(
        subtitle,
        style: textTheme.bodySmall?.copyWith(color: AppColors.greyC5),
      ),
      onTap: onTap,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      margin: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(child: child),
    );
  }
}
