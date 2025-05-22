import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const SpinKitFadingCircle(color: Colors.white),
      ),
    );
  }
}

class SquareOverlay extends StatelessWidget {
  const SquareOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: const Alignment(0, -0.2),
      child: Container(
        width: 96,
        height: 96,
        color: Colors.amber,
      ),
    );
  }
}
