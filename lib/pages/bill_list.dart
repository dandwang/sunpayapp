import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../utils/routes.dart';
import '../widgets/views.dart';
import '/widgets/scaffolds.dart';

class BillListPage extends ConsumerWidget {
  const BillListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      appBar: ScaffoldAppBar(
        title: Text(context.t.bill.self),
        actions: [
          TextButton.icon(
            onPressed: () {
              context.pushNamed(AppRoute.exportBills.name);
            },
            // style: TextButton.styleFrom(
            //   padding: .zero,
            //   minimumSize: .zero,
            //   tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            // ),
            // icon: const Icon(Icons.launch),
            icon: Image.asset('assets/export.png', width: 18),
            label: Text(t.exportBills.title, style: const .new(fontSize: 14, fontWeight: .w500)),
          )
        ],
      ),
      body: const SafeArea(child: BillListView()),
    );
  }
}
