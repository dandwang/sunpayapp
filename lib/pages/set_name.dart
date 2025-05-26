import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/views.dart';

class SetNamePage extends StatelessWidget {
  const SetNamePage({ 
    super.key,
    required this.phoneNumber,
    required this.verificationCode
  });
  final String phoneNumber;
  final String verificationCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: GestureDetector(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15),
                child: TitleTile('Set Name and Password'),
              ),
              const SizedBox(height: 30),
              _NameInput(),
              const SizedBox(height: 20),
              _PasswordInput(),
              const SizedBox(height: 40),
              _SubmitButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _NameInput extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(inputProvider(InputFamilies.setName), (_, __) {});
    return TextInputView(
      title: 'Name',
      placeholder: 'Enter', 
      onChanged: (text) {
        ref.read(inputProvider(InputFamilies.setName).notifier).set(text);
      },
    );
  }
}

class _PasswordInput extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(inputProvider(InputFamilies.setPassword), (_, __) {});
    final visibleProvider = boolValueProvider(BoolValueFamilies.setNamePasswordVisible);
    final visible = ref.watch(visibleProvider);
    return TextInputView(
      title: 'New Password',
      placeholder: 'Enter',
      obscureText: !visible, 
      trailing: IconButton(
        onPressed: () {
          ref.watch(visibleProvider.notifier).set(!visible);
        }, 
        icon: Icon(
          visible ? Icons.visibility : Icons.visibility_off, 
          size: 18,
        ),
      ),
      onChanged: (text) {
        ref.read(inputProvider(InputFamilies.setPassword).notifier).set(text);
      },
    );
  }
}

class _SubmitButton extends ConsumerWidget {

  onSubmit(WidgetRef ref) async {
    final name = ref.watch(inputProvider(InputFamilies.setName));
    final password = ref.watch(inputProvider(InputFamilies.setPassword));
    if (name.length < 2 || name.length > 16) {
      return showToast('请输入2-16个字符的名称');
    } 
    ref.watch(boolValueProvider(BoolValueFamilies.setNameLoading).notifier).set(true);
    await Future.delayed(Duration(seconds: 3));
    ref.context.goNamed(AppRoute.pinCodeSetting.name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(boolValueProvider(BoolValueFamilies.setNameLoading));
    final name = ref.watch(inputProvider(InputFamilies.setName));
    final password = ref.watch(inputProvider(InputFamilies.setPassword));
    final disabled = name.isEmpty || password.isEmpty;
    final state = switch (loading) {
      true => ButtonState.loading,
      _ => disabled ? ButtonState.disabled : ButtonState.enabled
    };
    return StateButton(
      label: 'Done', 
      state: state,
      onPressed: () => onSubmit(ref),
    );
  }
}