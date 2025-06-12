import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/lock_screen_authentication.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../models/customer_service.dart';
import '../i18n/strings.g.dart';

showCustomerService(BuildContext context) {
  final page = const CustomerServicePage();
  final route = CupertinoPageRoute(builder: (_) => page,);
  Navigator.of(context).push(route);
}

class CustomerServicePage extends StatelessWidget {
  const CustomerServicePage({ 
    super.key,
    this.attachedLockScreen = false,
  });
  final bool attachedLockScreen;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t.customerService.self),
        automaticallyImplyLeading: !attachedLockScreen,
        leading: attachedLockScreen
          ? BackButton(
              onPressed: () {
                LockScreenAuth.instance.removeCustomerService();
              },
            )
          : null,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24, width: double.infinity,),
            Image.asset('assets/sign_logo.png'),
            const SizedBox(height: 34,),
            Expanded(child: _ServicesListView(),),
          ],
        )
      ),
    );
  }
}

/// list of servicers
class _ServicesListView extends ConsumerWidget {

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(apiGetCustomerServicesProvider);
    return switch (services) {
      AsyncData(:final value) => 
        ListView.separated(
          padding: const EdgeInsets.only(top: 15),
          itemBuilder: (context, index) {
            return _ServicerTile(data: value[index],);
          }, 
          separatorBuilder: (_, __) => const SizedBox(height: 10,), 
          itemCount: value.length
        ),
      AsyncError(:final error) => Text('$error'),
      _ => const CupertinoActivityIndicator()
    };
  }
}

/// each of service item
class _ServicerTile extends StatelessWidget {
  const _ServicerTile({ required this.data });
  final CustomerService data;

  onTap() async {
    if (data.content.startsWith('http')) {
      if (await canLaunchUrlString(data.content)) {
        launchUrlString(data.content, mode: LaunchMode.inAppBrowserView);
      }
    } else {
      launchUrlString("https://t.me/${data.content.replaceFirst("@", "")}");
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final child = Container(
      height: 75,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.greyEE)
      ),
      child: Row(
        spacing: 10,
        children: [
          Image.asset('assets/contact_us.png'),
          Expanded(
            child: Text(
              data.name, 
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.text,
              ),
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
    return GestureDetector(
      onTap: onTap,
      child: child,
    );
  }
}