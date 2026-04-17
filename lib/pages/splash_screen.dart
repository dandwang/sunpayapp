import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '/providers/access_token.dart';
import '/utils/routes.dart';

class SplashScreenPage extends ConsumerStatefulWidget {

  const SplashScreenPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SplashScreenPageState();
}

class _SplashScreenPageState extends ConsumerState<SplashScreenPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      final accessToken = ref.read(accessTokenProvider);
      final initialLocation = accessToken == null
          ? AppRoute.login.path
          : AppRoute.home.path;
      // ignore: use_build_context_synchronously
      ref.context.go(initialLocation);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/splash.jpeg', fit: BoxFit.fill);
  }
}
