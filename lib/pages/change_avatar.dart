import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/providers/me.dart';
import 'package:sunpay/utils/sheets.dart';
import 'package:sunpay/widgets/sheets.dart';

import '../widgets/user.dart';

class ChangeAvatarPage extends ConsumerWidget {
  const ChangeAvatarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
        title: const Text('头像', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            onPressed: () {
              showAppSheet(
                context,
                builder: (_) => EditAvatarSheet(ref),
              );
            },
            icon: const Icon(Icons.more_horiz),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Container(
            width: double.infinity,
            color: Colors.white,
            child: FittedBox(child: Avatar(user: me)),
          ),
        ),
      ),
    );
  }
}
