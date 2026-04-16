import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../models/cost_of_living.dart';
import '../providers/cost_of_living.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../utils/overlays.dart';
import '../utils/dialogs.dart';
import '/widgets/scaffolds.dart';

/// 缴费
///
/// 话费-水费-电费
class CostOfLivingPage extends StatelessWidget {
  const CostOfLivingPage({super.key, this.automaticallyImplyLeading = true});
  final bool automaticallyImplyLeading;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: ScaffoldAppBar(
        title: Text(t.costOfLiving.self),
        automaticallyImplyLeading: automaticallyImplyLeading,
      ),
      body: const SafeArea(
        child: Column(
          spacing: 10,
          children: [
            _ListTile(ColMode.phone),
            _ListTile(ColMode.elec),
            _ListTile(ColMode.water),
          ],
        ),
      ),
    );
  }
}

class _ListTile extends ConsumerWidget {
  const _ListTile(this.mode);
  final ColMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final desc = ref.watch(fetchBillsDescriptionProvider(mode));
    if (desc is! AsyncData) {
      return const SizedBox();
    }

    final config = (desc as AsyncData<ColDescription>).value;
    final textTheme = Theme.of(context).textTheme;

    final assetName = switch (mode) {
      ColMode.phone => 'phone_bill.png',
      ColMode.elec => 'elec_bill.png',
      ColMode.water => 'water_bill.png',
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.background),
      ),
      child: ListTile(
        leading: Image.asset('assets/$assetName'),
        title: Text(config.title ?? '--', style: textTheme.bodyLarge),
        subtitle: Text(
          config.description ?? '--',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.grey21),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 12,
          color: AppColors.grey8F,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15),
        onTap: () => onTap(ref),
      ),
    );
  }

  void onTap(WidgetRef ref) async {
    switch (mode) {
      case ColMode.phone:
        ref.context.pushNamed(AppRoute.phoneBill.name);
        break;
      case ColMode.elec:
        try {
          showLoading();
          final config = await ref.refresh(getElecBillConfigProvider.future);
          if (!ref.context.mounted) return;
          if (!config.status) {
            return prevent(ref.context);
          }
          ref.context.pushNamed(AppRoute.elecBill.name);
        } catch (e) {
          return prevent(ref.context);
        } finally {
          hideLoading();
        }
        break;
      default:
        try {
          showLoading();
          final config = await ref.refresh(getWaterBillConfigProvider.future);
          if (!ref.context.mounted) return;
          if (!config.status) {
            return prevent(ref.context);
          }
          ref.context.pushNamed(AppRoute.waterBill.name);
        } catch (e) {
          if (ref.context.mounted) {
            prevent(ref.context);
          }
        } finally {
          hideLoading();
        }
        break;
    }
  }

  void prevent(BuildContext context) {
    showAppDialog(
      context: context,
      titleText: t.common.tips,
      contentText: t.costOfLiving.disabledFeature,
      confirmButtonText: t.common.confirm,
    );
  }
}
