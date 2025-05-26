import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/me.dart' show meProvider;

class MePage extends ConsumerWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const _UserProfile(),
            const SizedBox(height: 16),
            const _Promotion(),
            const SizedBox(height: 16),
            const _Settings(),
          ],
        ),
      ),
    );
  }
}

class _UserProfile extends ConsumerWidget {
  const _UserProfile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    const spacing = SizedBox(width: 10);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Row(
            children: [
              switch (me) {
                final me? => CircleAvatar(
                  radius: 20,
                  backgroundImage: CachedNetworkImageProvider(me.image),
                ),
                null => const Icon(Icons.person),
              },
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(me?.firstName ?? ''),
                    Text(me?.lastName ?? ''),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.keyboard_arrow_right),
              ),
            ],
          ),
          const SizedBox(height: 24),
          IntrinsicHeight(
            child: Row(
              children: [
                _Fund(
                  amount: '100',
                  title: '可用余额',
                  operation: '入金',
                  onPressed: () {
                    print('balance');
                  },
                ),
                spacing,
                _Fund(
                  amount: '100',
                  title: '提现冻结',
                  operation: '提现',
                  onPressed: () {
                    print('withdraw');
                  },
                ),
                spacing,
                _Fund(
                  amount: '100',
                  title: '代收佣金',
                  operation: '账单',
                  onPressed: () {
                    print('bill');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fund extends StatelessWidget {
  final String amount;
  final String title;
  final String operation;
  final VoidCallback? onPressed;

  const _Fund({
    this.onPressed,
    required this.amount,
    required this.title,
    required this.operation,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(amount),
          Expanded(child: Text(title)),
          FilledButton(onPressed: onPressed, child: Text(operation)),
        ],
      ),
    );
  }
}

class _Promotion extends ConsumerWidget {
  const _Promotion();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    const spacing = SizedBox(height: 8);
    final style = Theme.of(
      context,
    ).textTheme.labelMedium!.copyWith(color: Colors.blueAccent);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(0),
            minTileHeight: 40,
            leading: Text(
              '邀请推广',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            trailing: const Icon(Icons.keyboard_arrow_right),
            onTap: () {
              print('promotion detail');
            },
          ),
          Row(
            children: [
              Column(
                children: [
                  Text(
                    me?.invitationCode ?? '',
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium!.copyWith(color: Colors.redAccent),
                  ),
                  spacing,
                  const Text('我的推广码'),
                  spacing,
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          print('copy');
                        },
                        child: Text('复制', style: style),
                      ),
                      const SizedBox(width: 16),
                      TextButton(
                        onPressed: () {
                          print('share');
                        },
                        child: Text('分享', style: style),
                      ),
                    ],
                  ),
                ],
              ),
              const Expanded(
                child: Column(
                  children: [
                    _Referral(1, 12, 123),
                    SizedBox(height: 10),
                    _Referral(2, 22, 223),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _Referral extends StatelessWidget {
  final int level;
  final int numberOfReferrals;
  final int numberOfBills;
  const _Referral(this.level, this.numberOfReferrals, this.numberOfBills);

  @override
  Widget build(BuildContext context) {
    const spacing = SizedBox(width: 16);
    return Row(
      children: [
        spacing,
        Expanded(
          child: Column(
            children: [Text('$numberOfReferrals'), Text('推广$level级')],
          ),
        ),
        spacing,
        Expanded(
          child: Column(children: [Text('$numberOfBills'), Text('$level级下单')]),
        ),
        spacing,
      ],
    );
  }
}

class _Settings extends ConsumerWidget {
  const _Settings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const divider = Divider(color: Colors.black12);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          const Text('设置'),
          const SizedBox(height: 12),
          divider,
          ListTile(
            contentPadding: const EdgeInsets.all(0),
            leading: const Text('登录密码'),
            trailing: const Icon(Icons.keyboard_arrow_right),
            onTap: () {
              print('password');
            },
          ),
          divider,
          ListTile(
            contentPadding: const EdgeInsets.all(0),
            leading: const Text('支付密码'),
            trailing: const Icon(Icons.keyboard_arrow_right),
            onTap: () {
              print('password');
            },
          ),
          divider,
          ListTile(
            contentPadding: const EdgeInsets.all(0),
            leading: const Text('收货地址'),
            trailing: const Icon(Icons.keyboard_arrow_right),
            onTap: () {
              print('password');
            },
          ),
          divider,
          ListTile(
            contentPadding: const EdgeInsets.all(0),
            leading: const Text('个人资料'),
            trailing: const Icon(Icons.keyboard_arrow_right),
            onTap: () {
              ref.read(meProvider.notifier).logout();
            },
          ),
        ],
      ),
    );
  }
}
