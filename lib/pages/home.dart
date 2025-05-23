import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../utils/modal_bottom_sheets.dart';
import '../utils/overlays.dart';
import '../widgets/buttons.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t.navigationBar.home),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.music_video)),
        ],
      ),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              alignment: Alignment.centerLeft,
              child: Image.asset('assets/home_logo.png'),
            ),
            const SizedBox(height: 16),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ColumnButton(
                    icon: 'assets/home_khqr.png',
                    text: 'KHQR',
                  ),
                  ColumnButton(
                    icon: 'assets/home_account.png',
                    text: 'Accounts',
                  ),
                  ColumnButton(
                    icon: 'assets/home_favorite.png',
                    text: 'Favorites',
                  ),
                  ColumnButton(
                    icon: 'assets/home_transfer.png',
                    text: 'Transfer',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
