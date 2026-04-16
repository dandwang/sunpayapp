import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/me.dart';
import '../utils/overlays.dart';
import '../widgets/inputs.dart';
import '../widgets/wrappers.dart';
import '/widgets/scaffolds.dart';

class ChangeNicknamePage extends ConsumerWidget {
  const ChangeNicknamePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final nicknameProvider = textInputProvider(TextInputClan.changeNickname);
    final nickname = ref.watch(nicknameProvider);
    return AppScaffold(
      appBar: ScaffoldAppBar(
        leadingWidth: 100,
        leading: Row(
          children: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
              },
              child: Text(t.common.cancel),
            ),
          ],
        ),
        title: Text(t.user.nickname),
        actions: [
          TextButton(
            onPressed: () async {
              await _updateNickname(ref, nickname);
              if (!context.mounted) return;
              Navigator.of(context).pop();
            },
            child: Text(t.common.save),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            BoxWrapper(
              margin: const EdgeInsets.all(16),
              child: AppTextInput(
                inputProvider: nicknameProvider,
                initialText: me?.nickname,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateNickname(WidgetRef ref, String nickname) async {
    if (nickname.isEmpty) return;
    try {
      showLoading();
      await ref.read(apiUpdateMyNicknameProvider(nickname: nickname).future);
      ref.read(meProvider.notifier).reload();
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideLoading();
    }
  }
}
