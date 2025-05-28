import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/sheets.dart';
import '../utils/overlays.dart';

class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('订单详情'),
        actions: [
          IconButton(
            onPressed: () {
              showSheet(
                context,
                builder:
                    (_) => ListView(
                      shrinkWrap: true,
                      children: [
                        ListTile(
                          title: const Text('1'),
                          onTap: () async {
                            // showToast('hi');
                            showLoading();
                            await Future.delayed(const Duration(seconds: 3));
                            hideLoading();
                          },
                        ),
                        ListTile(
                          title: const Text('2'),
                          onTap: () {
                          },
                        ),
                        const ListTile(title: Text('3')),
                        const ListTile(title: Text('4')),
                        const ListTile(title: Text('5')),
                        const ListTile(title: Text('6')),
                        const ListTile(title: Text('2')),
                        const ListTile(title: Text('3')),
                        const ListTile(title: Text('4')),
                        const ListTile(title: Text('5')),
                        const ListTile(title: Text('6')),
                        const ListTile(title: Text('2')),
                        const ListTile(title: Text('3')),
                        const ListTile(title: Text('4')),
                      ],
                    ),
              );
            },
            icon: const Icon(Icons.music_video),
          ),
        ],
      ),
    );
  }
}
