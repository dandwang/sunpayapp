import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/providers/locale.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/widgets/tiles.dart';
import 'package:sunpay/widgets/wrappers.dart';

import '../models/coin.dart';
import 'images.dart';

class SheetTitle extends StatelessWidget {
  final String title;
  const SheetTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    const iconSize = 16.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          const IconButton(onPressed: null, icon: SizedBox(width: iconSize)),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.close, size: iconSize),
          ),
        ],
      ),
    );
  }
}

class SheetBottom extends StatelessWidget {
  const SheetBottom({super.key});

  @override
  Widget build(BuildContext context) {
    /// 添加一个最小高度, 不然在Android上靠近屏幕最底部
    final minHeight = max(MediaQuery.of(context).viewPadding.bottom, 15.0);
    return SizedBox(height: minHeight);
  }
}

class EditAvatarSheet extends ConsumerWidget {
  const EditAvatarSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _tile(title: '拍照', onTap: () {}),
      _divider(),
      _tile(title: '重新上传', onTap: () {}),
      _divider(),
      _tile(title: '保存', onTap: () {}),
      _divider(),
      _tile(
        title: '取消',
        onTap: () {
          Navigator.of(context).pop();
        },
      ),
      const SheetBottom(),
    ],
  );

  Widget _tile({required String title, VoidCallback? onTap}) => AppListTile(
    title: Text(title, textAlign: TextAlign.center),
    onTap: onTap,
  );

  Widget _divider() => const AppDivider();
}

class SelectCoinSheet extends StatefulWidget {
  final List<Coin> coins;
  final Coin? initialSelectedCoin;

  const SelectCoinSheet({
    super.key,
    required this.coins,
    this.initialSelectedCoin,
  });

  @override
  State<SelectCoinSheet> createState() => _SelectCoinSheetState();
}

class _SelectCoinSheetState extends State<SelectCoinSheet> {
  late ValueNotifier<Coin?> _selectedCoinNotifier;

  @override
  void initState() {
    super.initState();
    _selectedCoinNotifier = ValueNotifier(widget.initialSelectedCoin);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SheetTitle('选择币种'),
        _listView(widget.coins),
        const SheetBottom(),
      ],
    );
  }

  Widget _listView(List<Coin> coins) => ListView.separated(
    shrinkWrap: true,
    itemBuilder:
        (BuildContext context, int index) => ValueListenableBuilder(
          valueListenable: _selectedCoinNotifier,
          builder:
              (context, coin, _) => _tile(
                widget.coins[index],
                coin?.code == widget.coins[index].code,
              ),
        ),
    separatorBuilder:
        (BuildContext context, int index) => const SizedBox(height: 4),
    itemCount: widget.coins.length,
  );

  Widget _tile(Coin coin, bool isSelected) => BoxWrapper(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: ListTile(
      onTap: () {
        _selectedCoinNotifier.value = coin;
        Navigator.of(context).pop(coin);
      },
      leading: UriImage(coin.icon, size: 36),
      title: Text(coin.code ?? ''),
      trailing: Image.asset(
        isSelected ? 'assets/checked.png' : 'assets/unchecked.png',
      ),
    ),
  );
}

class LanguageSheet extends ConsumerWidget {
  const LanguageSheet({ super.key, });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.read(languageProvider);
    Widget child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 5,),
        Container(
          width: 45,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.greyEE,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 15,),
        Text(
          context.t.languageSettings.self,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 15,),
        const Divider(color: AppColors.greyEE, thickness: 0, height: 1,),
        const SizedBox(height: 10,),
        ListTile(
          leading: const CircleAvatar(radius: 18,),
          title: Text(context.t.languageSettings.en),
          trailing: language == 'en' || language == null
            ? Image.asset('assets/checked.png', color: AppColors.primary,)
            : null,
          onTap: () {
            ref.read(languageProvider.notifier).set('en');
          },
        ),
        ListTile(
          leading: CircleAvatar(radius: 18, child: Image.asset('assets/earth.png'),),
          title: Text(context.t.languageSettings.km),
          trailing: language == 'km'
            ? Image.asset('assets/checked.png', color: AppColors.primary,)
            : null,
          onTap: () {
            ref.read(languageProvider.notifier).set('km');
          },
        ),
        ListTile(
          leading: const CircleAvatar(radius: 18,),
          title: Text(context.t.languageSettings.zh),
          trailing: language == 'zh'
            ? Image.asset('assets/checked.png', color: AppColors.primary,)
            : null,
          onTap: () {
            ref.read(languageProvider.notifier).set('zh');
          },
        ),
        const SizedBox(height: 24,),
      ],
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16)
        )
      ),
      child: child,
    );
  }
}

class ContactUsSheet extends StatelessWidget {
  const ContactUsSheet({ super.key, });

  @override
  Widget build(BuildContext context) {
    Widget child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 5,),
        Container(
          width: 45,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.greyEE,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 15,),
        Text(
          context.t.common.select,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 15,),
        const Divider(color: AppColors.greyEE, thickness: 0, height: 1,),
        CupertinoButton(
          child: Text(
            'Call Us', 
            style: TextStyle(color: Colors.blue[600]),
          ), 
          onPressed: () {}
        ),
        const Divider(color: AppColors.greyEE, thickness: 0, height: 1,),
        CupertinoButton(
          child: Text(
            'Chat with us', 
            style: TextStyle(color: Colors.blue[600]),
          ), 
          onPressed: () {}
        ),
        const Divider(color: AppColors.greyEE, thickness: 0, height: 1,),
        const SizedBox(height: 24,),
      ],
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16)
        )
      ),
      child: child,
    );
  }
}