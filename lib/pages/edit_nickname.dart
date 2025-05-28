import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/widgets/input.dart';

import '../providers/me.dart';
import '../widgets/wrappers.dart';

class EditNicknamePage extends ConsumerWidget {
  const EditNicknamePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final nicknameProvider = inputProvider(InputFamilies.editNickname);
    final nickname = ref.watch(nicknameProvider);
    final resetProvider = stringValueProvider(StringValueFamilies.general);
    return Scaffold(
      appBar: AppBar(
        leading: TextButton(
          onPressed: () {
            print('nickname $nickname');
            Navigator.of(context).pop();
          },
          child: const Text('取消'),
        ),
        title: const Text('昵称'),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(resetProvider.notifier).set('fuck');
            },
            child: const Text('保存'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            BoxWrapper(
              margin: const EdgeInsets.all(16),
              child: InputWidget(
                inputProvider: nicknameProvider,
                resetProvider: resetProvider,
                initialText: me?.nickname ?? '',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
