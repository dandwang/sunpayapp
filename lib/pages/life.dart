import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../providers/cost_of_living.dart';
import '../utils/colors.dart';

class LifePage extends ConsumerWidget {
  const LifePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mobileFuture = ref.watch(lifePaymentListProvider.future);
    final electricityFuture = ref.watch(fetchBillsDescriptionProvider(ColMode.elec).future);
    final waterFuture = ref.watch(fetchBillsDescriptionProvider(ColMode.water).future);
    final futures = await Future.wait([mobileFuture, electricityFuture, waterFuture]);
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/life_background.png'),
          fit: .fill,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text(
            t.life.title,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          child: ListView(
            children: [
              _EquantListView(
                margin: const EdgeInsets.all(16),
                itemCount: 4,
                totalLength: MediaQuery.of(context).size.width,
                separatorLength: 2,
                itemBuilder: (_, i) => _LifeButton(i),
                separatorBuilder: (_, i) => Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: const DottedLine(
                    direction: Axis.vertical,
                    dashLength: 2,
                    dashColor: AppColors.greyD5,
                    lineThickness: 1,
                  ),
                ),
              ),
              Text('data'),
              Text('data'),
            ],
          ),
        ),
      ),
    );
  }
}

class _EquantListView extends StatelessWidget {
  final EdgeInsets margin;
  final int itemCount;
  final double separatorLength;
  final double totalLength;
  final Widget Function(BuildContext, int) itemBuilder;
  final Widget Function(BuildContext, int) separatorBuilder;

  const _EquantListView({
    this.margin = EdgeInsets.zero,
    required this.itemCount,
    required this.totalLength,
    required this.separatorLength,
    required this.itemBuilder,
    required this.separatorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    print(
      'itemCount $itemCount totalLength $totalLength separatorLength $separatorLength',
    );
    final itemLength =
        (totalLength -
            margin.left -
            margin.right -
            (itemCount - 1) * separatorLength) /
        itemCount;
    print('itemLength $itemLength');
    return Container(
      margin: margin,
      height: itemLength,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
      clipBehavior: .hardEdge,
      child: ListView.separated(
        scrollDirection: .horizontal,
        itemBuilder: (context, i) =>
            SizedBox(width: itemLength, child: itemBuilder(context, i)),
        separatorBuilder: (_, i) => SizedBox(
          width: separatorLength,
          child: separatorBuilder(context, i),
        ),
        itemCount: itemCount,
      ),
    );
  }
}

class _LifeButton extends StatelessWidget {
  final int index;

  const _LifeButton(this.index);

  @override
  Widget build(BuildContext context) {
    final iconString = _icon(index);
    if (iconString == null) return Container(color: Colors.white);
    final labelString = _label(index)!;
    return InkWell(
      onTap: () {
        print('tap $index');
      },
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            const SizedBox(height: 16),
            Image.asset(iconString),
            const SizedBox(height: 4),
            Text(labelString),
          ],
        ),
      ),
    );
  }

  String? _icon(int index) => switch (index) {
    0 => 'assets/life_mobile.png',
    1 => 'assets/life_electricity.png',
    2 => 'assets/life_water.png',
    _ => null,
  };

  String? _label(int index) => switch (index) {
    0 => '话费',
    1 => '电费',
    2 => '水费',
    _ => null,
  };
}
