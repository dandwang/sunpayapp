import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../widgets/views.dart';

class BillListPage extends ConsumerWidget {
  const BillListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t.bill.self),
        actions: [
          TextButton(
            onPressed: () {
              context.pushNamed(AppRoute.exportBills.name);
            },
            // style: TextButton.styleFrom(
            //   padding: .zero,
            //   minimumSize: .zero,
            //   tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            // ),
            child: Text(t.exportBills.title, style: const .new(fontSize: 14, color: AppColors.primary)),
          )
        ],
      ),
      body: const SafeArea(child: BillListView()),
    );
  }
}
