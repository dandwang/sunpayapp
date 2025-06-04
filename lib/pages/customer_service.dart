import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../models/customer_service.dart';
import '../i18n/strings.g.dart';

showCustomerService(BuildContext context, List<CustomerService> items) {
  final page = _CustomerServicePage(items: items);
  final route = CupertinoPageRoute(builder: (_) => page,);
  Navigator.of(context).push(route);
}

class _CustomerServicePage extends StatelessWidget {
  const _CustomerServicePage({ required this.items });
  final List<CustomerService> items;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t.customerService.self),
      ),
      body: SafeArea(
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 1, 
              child: Image.asset('assets/sign_logo.png'),
            ),
            const SizedBox(height: 10,),
            Expanded(child: _ServicesListView(items: items,),),
          ],
        )
      ),
    );
  }
}

/// list of servicers
class _ServicesListView extends ConsumerWidget {
  const _ServicesListView({ required this.items });
  final List<CustomerService> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: const EdgeInsets.only(top: 15),
      itemBuilder: (context, index) {
        return _ServicerTile(data: items[index]);
      },
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemCount: items.length,
    );
  }
}

/// each of service item
class _ServicerTile extends StatelessWidget {
  const _ServicerTile({ required this.data });
  final CustomerService data;

  onTap() async {
    // if (data.contact.startsWith("http")) {
    //   if (await canLaunchUrlString(data.contact)) {
    //     launchUrlString(data.contact, mode: LaunchMode.inAppBrowserView);
    //   }
    // } else {
    //   launchUrlString("https://t.me/${data.contact.replaceFirst("@", "")}");
    // }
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
              '客户名称', 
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