import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../utils/modal_bottom_sheets.dart';
import '../utils/overlays.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t.navigationBar.home),
        actions: [
          IconButton(
            onPressed: () {
              showMbs(
                context,
                builder:
                    (_) => ListView(
                      shrinkWrap: true,
                      children: [
                        ListTile(
                          title: Text('1'),
                          onTap: () async {
                            print('tap 1');
                            showToast('hi');
                            showLoading();
                            await Future.delayed(const Duration(seconds: 3));
                            hideLoading();
                          },
                        ),
                        ListTile(
                          title: Text('2'),
                          onTap: () {
                            print('tap 2');
                          },
                        ),
                        ListTile(title: Text('3')),
                        ListTile(title: Text('4')),
                        ListTile(title: Text('5')),
                        ListTile(title: Text('6')),
                        ListTile(title: Text('2')),
                        ListTile(title: Text('3')),
                        ListTile(title: Text('4')),
                        ListTile(title: Text('5')),
                        ListTile(title: Text('6')),
                        ListTile(title: Text('2')),
                        ListTile(title: Text('3')),
                        ListTile(title: Text('4')),
                      ],
                    ),
              );
            },
            icon: const Icon(Icons.music_video),
          ),
        ],
      ),
      body: const SafeArea(child: Column(children: [SizedBox(height: 16)])),
    );
  }
}
