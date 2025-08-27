import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class SplashScreenPage extends StatefulWidget {
  const SplashScreenPage({ super.key, required this.rootRoutePath, });

  final String rootRoutePath;

  @override
  State<StatefulWidget> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage> {
  int keepSeconds = 2;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: keepSeconds), () {
      context.go(widget.rootRoutePath);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/splash.jpeg', fit: BoxFit.fill,);
  }
}