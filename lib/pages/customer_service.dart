import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../i18n/strings.g.dart';
import '../models/customer_service.dart';
import '../providers/apis.dart';
import '../utils/colors.dart';
import '/widgets/scaffolds.dart';
import '/utils/sheets.dart';
import '/widgets/sheets.dart';

void showCustomerService(BuildContext context) async {
  showAppSheet(context, builder: (_) => const ContactUsSheet());
}

class CustomerServicePage extends StatelessWidget {
  const CustomerServicePage({
    super.key,
    this.attachedLockScreen = false,
    required this.type
  });
  final bool attachedLockScreen;
  final CustomerServiceType type;

  @override
  Widget build(BuildContext context) {
    final title = switch (type.value) {
      'PHONE' => type.label,
      'TELEGRAM' => type.label,
      _ => t.customerService.self
    };
    return AppScaffold(
      appBar: ScaffoldAppBar(
        title: Text(title),
        automaticallyImplyLeading: !attachedLockScreen,
        leading:
            attachedLockScreen
                ? BackButton(
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).pop();
                  },
                )
                : null,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24, width: double.infinity),
            AspectRatio(
              aspectRatio: 2,
              child: SvgPicture.asset('assets/customer_service.svg'),
            ),
            if (type.value == 'PHONE')
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
                child: Text(t.customerService.hintText, textAlign: TextAlign.center,),
              ),
            const SizedBox(height: 24),
            Expanded(child: _ServicesListView(type: type,)),
          ],
        ),
      ),
    );
  }
}

/// list of servicers
class _ServicesListView extends ConsumerWidget {
  const _ServicesListView({required this.type});
  final CustomerServiceType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(apiGetCustomerServicesProvider(type));
    return switch (services) {
      AsyncData(:final value) => ListView.separated(
        padding: const EdgeInsets.only(top: 15),
        itemBuilder: (context, index) {
          return _ServicerTile(data: value[index]);
        },
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemCount: value.length,
      ),
      AsyncError(:final error) => Text('$error'),
      _ => const CupertinoActivityIndicator(),
    };
  }
}

/// each of service item
class _ServicerTile extends StatelessWidget {
  const _ServicerTile({required this.data});
  final CustomerService data;

  void onTap() async {
    switch (data.bizType) {
      case 'PHONE':
        final uri = Uri(scheme: 'tel', path: data.content);
        launchUrlString(uri.toString());
        break;
      case 'TELEGRAM':
        if (data.content.startsWith('http')) {
          if (await canLaunchUrlString(data.content)) {
            launchUrlString(data.content, mode: LaunchMode.inAppBrowserView);
          }
        } else {
          launchUrlString("https://t.me/${data.content.replaceFirst("@", "")}");
        }
        break;
      default:
        launchUrlString(data.content);
    }
  }

  @override
  Widget build(BuildContext context) {
    final assetName = switch (data.bizType) {
      'PHONE' => 'assets/contact_us_phone.png',
      _ => 'assets/contact_us.png',
    };

    final child = Container(
      height: 75,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.greyEE),
      ),
      child: Row(
        spacing: 10,
        children: [
          Image.asset(assetName),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (data.bizType == 'PHONE')
                  Text(
                    data.content,
                    style: const TextStyle(fontWeight: .bold, fontSize: 14),
                  ),
                Text(
                  data.name,
                  style: const TextStyle(fontSize: 12, color: AppColors.grey77),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            size: 12,
            color: AppColors.grey8F,
          ),
        ],
      ),
    );
    return GestureDetector(onTap: onTap, child: child);
  }
}
