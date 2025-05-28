import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/transfer.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/widgets/pin_code_input.dart';

/// 验证PIN码
/// 
/// 该页面不做任何多余的事, 仅验证PIN码, 成功返回true, 退出返回null
Future<bool?> showPinCodeVerify(
  BuildContext context, { 
    PinCodeContentView contentView = const DefaultPinCodeContentView(), 
  }
) async {
  final page = _PinCodeVerifyPage(contentView: contentView,);
  final route = MaterialPageRoute<bool>(builder: (_) => page);
  return Navigator.of(context, rootNavigator: true).push(route);
}

abstract class PinCodeContentView extends StatelessWidget {
  const PinCodeContentView({super.key});
}

/// 默认内容视图
class DefaultPinCodeContentView extends PinCodeContentView {
  const DefaultPinCodeContentView({ super.key });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Text(
            t.pinCoderVerify.title, 
            style: const TextStyle(fontSize: 28, color: AppColors.text,),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 67),
          child: Text(
            t.pinCoderVerify.hintText,
            style: const TextStyle(fontSize: 14, color: AppColors.grey8F,),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class TransferPinCodeContentView extends PinCodeContentView {
  const TransferPinCodeContentView({ super.key, required this.data });
  final TransferPreview data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      spacing: 5,
      children: [
        Image.asset('assets/transfer_trans.png'),
        Text(
          'You are about to transfer',
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.text
          ),
        ),
        SizedBox(
          height: 25,
          child: Row(
            spacing: 5,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                data.amount, 
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.text,
                  fontSize: 20,
                ),
              ),
              Text(
                data.coin,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.grey8F,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 25,
          child: Row(
            spacing: 5,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'to',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.grey8F,
                ),
              ),
              Text(
                data.user.id, 
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.text,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

mixin _Providers {
  InputProvider get codeProvider => inputProvider(InputFamilies.pinCode);
  StringValueProvider get errorProvider => stringValueProvider(StringValueFamilies.pinCodeError);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueFamilies.pinCodeVerifying);
  BoolValueProvider get lockProvider => boolValueProvider(BoolValueFamilies.pinCodeLocked);
}

class _PinCodeVerifyPage extends StatelessWidget {
  const _PinCodeVerifyPage({ required this.contentView });
  final Widget contentView;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          const SizedBox(height: 30,),
          contentView,
          const SizedBox(height: 30,),
          _ErrorText(),
          const SizedBox(height: 10,),
          _Inputs(),
          const Spacer(),
        ],
      ),
    );
  }
}

class _ErrorText extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(errorProvider);
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Center(
        child: Text(
          error,
          style: const TextStyle(fontSize: 12, color: Colors.red,),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _Inputs extends ConsumerWidget with _Providers {

  onSubmit(WidgetRef ref) async {
    ref.read(loadingProvider.notifier).set(true);
    /// 模拟验证
    try {
      await Future.delayed(const Duration(seconds: 3));
      Navigator.of(ref.context, rootNavigator: true).pop(true);
    } catch (e) {
      ref.read(errorProvider.notifier).set('密码错误, 还剩4次机会');
      ref.read(loadingProvider.notifier).set(false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(loadingProvider);
    final locked = ref.watch(lockProvider);
    return Stack(
      children: [
        PinCodeInput(
          locked: locked,
          onSubmitted: (code) => onSubmit(ref),
        ),
        if (loading)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(color: Colors.white,),
              child: Column(
                spacing: 20,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/transfer_sunpay.png'),
                  const SizedBox(
                    width: 80,
                    height: 60,
                    child: LoadingIndicator(
                      indicatorType: Indicator.ballPulse,
                      colors: [AppColors.primary],
                    ),
                  )
                ],
              ),
            )
          ),
      ],
    );
  }
}