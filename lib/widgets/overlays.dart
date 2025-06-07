import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:sunpay/extensions/text_style.dart';
import 'package:sunpay/utils/colors.dart';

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

class LoadingIndicatorOverlay extends StatelessWidget {
  const LoadingIndicatorOverlay({
    super.key,
    required this.indicator,
    this.text
  });
  final Indicator indicator;
  final String? text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 80,
        height: 80,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LoadingIndicator(
              indicatorType: indicator,
              colors: [AppColors.primary],
            ),
            if (text != null)
              Text(text!, style: const TextStyle().small().grey8F(),)
          ],
        )
      ),
    );
  }
}