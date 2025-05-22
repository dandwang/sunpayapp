import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/web.dart';
import '../pages/home.dart';
import '../pages/live.dart';
import '../pages/login.dart';
import '../pages/me.dart';
import '../pages/message_list.dart';
import '../pages/order_detail.dart';
import '../pages/order_list.dart';
import '../pages/signup.dart';
import '../pages/web.dart';
import '../utils/globals.dart';
import '../utils/logger.dart';
import '../utils/routes.dart';
import 'access_token.dart';

part 'router.g.dart';

@riverpod
GoRouter router(Ref ref) {
  logRef(ref, 'RouterProvider');
  // NOTE: use ref.read here instead of ref.watch
  // because we need the state only on app launching
  final accessToken = ref.read(accessTokenProvider);
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation:
        accessToken == null
            ? '/${AppRoute.signup.name}'
            : '/${AppRoute.home.name}',
    routes: [
      GoRoute(
        name: AppRoute.signup.name,
        path: '/${AppRoute.signup.name}',
        builder: (context, state) => const SignupPage(),
      ),
      GoRoute(
        name: AppRoute.login.name,
        path: '/${AppRoute.login.name}',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        name: AppRoute.web.name,
        path: '/${AppRoute.web.name}',
        builder: (context, state) => WebPage(state.extra as Web),
      ),
      StatefulShellRoute.indexedStack(
        builder:
            (context, state, navigationShell) => Scaffold(
              body: navigationShell,
              bottomNavigationBar: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                currentIndex: navigationShell.currentIndex,
                items: _bottomTabBars.map((e) => e.item).toList(),
                onTap: (int index) => navigationShell.goBranch(index),
              ),
            ),
        branches: _bottomTabBars.map((e) => e.branch).toList(),
      ),
    ],
  );
}

typedef BottomTabBar =
    ({BottomNavigationBarItem item, StatefulShellBranch branch});
List<BottomTabBar> _bottomTabBars = [
  (
    item: BottomNavigationBarItem(icon: Container(), label: '首页'),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          name: AppRoute.home.name,
          path: '/${AppRoute.home.name}',
          builder: (context, state) => const HomePage(),
        ),
      ],
    ),
  ),
  (
    item: BottomNavigationBarItem(icon: Container(), label: '卡片'),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          name: AppRoute.orderList.name,
          path: '/${AppRoute.orderList.name}',
          builder: (context, state) => const OrderListPage(),
          routes: [
            GoRoute(
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoute.orderDetail.name,
              path: '/${AppRoute.orderDetail.name}',
              builder: (context, state) => const OrderDetailPage(),
            ),
          ],
        ),
      ],
    ),
  ),
  (
    item: BottomNavigationBarItem(icon: Container(), label: '扫码'),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          name: AppRoute.live.name,
          path: '/${AppRoute.live.name}',
          builder: (context, state) => const LivePage(),
        ),
      ],
    ),
  ),
  (
    item: BottomNavigationBarItem(icon: Container(), label: '账单'),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          name: AppRoute.messageList.name,
          path: '/${AppRoute.messageList.name}',
          builder: (context, state) => const MessageListPage(),
        ),
      ],
    ),
  ),
  (
    item: BottomNavigationBarItem(icon: Container(), label: '我的'),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          name: AppRoute.me.name,
          path: '/${AppRoute.me.name}',
          builder: (context, state) => const MePage(),
        ),
      ],
    ),
  ),
];
