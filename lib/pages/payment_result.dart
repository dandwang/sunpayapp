import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/payment.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/widgets/buttons.dart';

class PaymentResultPage extends StatelessWidget {
  const PaymentResultPage({
    super.key,
    required this.data,
  });
  final PaymentResult data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.greyF8,
      ),
      backgroundColor: AppColors.greyF8,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _ContentView(data: data,),
            if (data.status == PaymentStatus.succeed)
              _ExtraButtons(),
            StateButton(
              label: t.common.done, 
              state: ButtonState.enabled,
              onPressed: () {
                context.pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ContentView extends StatelessWidget {
  const _ContentView({ required this.data });
  final PaymentResult data;

  @override
  Widget build(BuildContext context) {
    final assetName = switch (data.status) {
      PaymentStatus.processing => 'payment_processing.png',
      PaymentStatus.succeed => 'payment_succeed.png',
      PaymentStatus.failed => 'payment_failed.png',
    };
    final statusText = switch (data.status) {
      PaymentStatus.processing => 'Processing',
      PaymentStatus.succeed => 'Success',
      PaymentStatus.failed => 'Failed',
    };
    Widget child = Column(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Image.asset('assets/$assetName'),
        const SizedBox(height: 10,),
        Text(
          statusText, 
          style: const TextStyle(fontSize: 20, color: AppColors.text,),
        ),
        const SizedBox(height: 15,),
        const SizedBox(
          height: 42,
          child: Row(
            spacing: 5,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '-100', 
                style: TextStyle(
                  fontSize: 34, 
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600
                ),
              ),
              Text(
                'USD', 
                style: TextStyle(fontSize: 16, color: AppColors.grey8F,),
              ),
            ],
          ),
        ),
      ],
    );
    child = Column(
      spacing: 20,
      children: [
        child,
        Image.asset('assets/payment_dotted_line.png'),
        _DetailView(),
      ],
    );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 15),
      padding: const EdgeInsets.only(left: 15, right: 15, bottom: 15, top: 25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _DetailView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _Tile(title: 'Transaction ID', subtitle: 'A1029301920319203'),
        _Tile(title: 'Transaction date', subtitle: 'May 3 2025 7:30AM'),
        _Tile(title: 'Paid Account', subtitle: '130 123 2312'),
        _Tile(title: 'Reference number', subtitle: '1234567890'),
        _Tile(title: 'Card', subtitle: 'A1029301920319203'),
        _Tile(title: 'Card Holder', subtitle: 'ZHANG DAPAO'),
        _Tile(title: 'Original amount', subtitle: '20.0 USD'),
        _Tile(title: 'Terminal name', subtitle: 'Sunpay'),
      ],
    );
  }
}

class _ExtraButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(
      fontSize: 12,
      color: AppColors.grey8F
    );
    return Row(
      spacing: 40,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CupertinoButton(
          child: Column(
            spacing: 5,
            children: [
              Image.asset('assets/payment_download.png'),
              const Text('Download', style: textStyle,),
            ],
          ), 
          onPressed: () {}
        ),
        CupertinoButton(
          child: Column(
            spacing: 5,
            children: [
              Image.asset('assets/payment_share.png'),
              const Text('Share to', style: textStyle,),
            ],
          ), 
          onPressed: () {}
        )
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.title,
    required this.subtitle
  });
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    return ListTile(
      minTileHeight: 35,
      contentPadding: EdgeInsets.zero,
      leading: Text(
        title, 
        style: textStyle?.copyWith(color: AppColors.grey8F,),
      ),
      trailing: Text(
        subtitle, 
        style: textStyle,
      ),
    );
  }
}