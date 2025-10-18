import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/router.dart';
import '../utils/routes.dart';

class SplashScreenPage extends ConsumerStatefulWidget {
  final String rootRoutePath;

  const SplashScreenPage({super.key, required this.rootRoutePath});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SplashScreenPageState();
}

class _SplashScreenPageState extends ConsumerState<SplashScreenPage> {
  int keepSeconds = 2;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: keepSeconds), () {
      if (!mounted) return;
      final router = ref.read(routerProvider);
      if (router.state.name == AppRoute.splashScreen.name) {
        context.go(widget.rootRoutePath);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/splash.jpeg', fit: BoxFit.fill);
  }
}
