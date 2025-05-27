import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/utils/sheets.dart';
import 'package:sunpay/widgets/sheets.dart';

import '../widgets/user.dart';

class EditAvatarPage extends ConsumerWidget {
  const EditAvatarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
        title: const Text('头像', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            onPressed: () {
              showSheet(context, builder: (context) => EditAvatarSheet());
            },
            icon: const Icon(Icons.more_horiz),
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          color: Colors.black,
          alignment: Alignment(0, 0),
          child: Container(
            width: double.infinity,
            color: Colors.blue,
            child: FittedBox(child: Avatar()),
          ),
        ),
      ),
    );
  }
}
