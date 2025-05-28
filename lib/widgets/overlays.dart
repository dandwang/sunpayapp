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

class ToastOverlay extends StatelessWidget {
  const ToastOverlay(this.text, { super.key, });
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          margin: const EdgeInsets.symmetric(horizontal: 67),
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 254, 216, 216).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(12)
          ),
          child: Text(
            text, 
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        )
      ],
    );
  }
}
