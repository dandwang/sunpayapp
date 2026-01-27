import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/overlays.dart';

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
      if (!mounted) return;
      hideOverlay();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/splash.jpeg', fit: BoxFit.fill);
  }
}
