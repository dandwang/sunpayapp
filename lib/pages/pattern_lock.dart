import 'package:better_pattern_lock/better_pattern_lock.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

import '../common/providers/countdown.dart';
import '../extensions/duration.dart';
import '../i18n/strings.g.dart';
import '../providers/local_auth.dart';
import '../providers/me.dart';
import '../providers/shared_preferences.dart';
import '../utils/colors.dart';
import '../utils/local_auth.dart';
import '../utils/overlays.dart';
import '../utils/sheets.dart';
import '../widgets/dot_grid.dart';
import '../widgets/sheets.dart';
import '../widgets/user.dart';
import 'customer_service.dart';

const _greyDD = Color(0xFFDDDDDD);

class SetPatternLockPage extends ConsumerStatefulWidget {
  const SetPatternLockPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SetPatternLockPageState();
}

class _SetPatternLockPageState extends ConsumerState<SetPatternLockPage> {
  final _lastPattern = ValueNotifier<List<int>?>(null);
  final _text = ValueNotifier(t.localAuth.pattern.tips.draw);
  final _textColor = ValueNotifier(Colors.black);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: const SizedBox.shrink(),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 48),
            FractionallySizedBox(
              widthFactor: 0.15,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    padding: EdgeInsets.all(constraints.maxWidth / 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(
                        Radius.circular(constraints.maxWidth / 2),
                      ),
                      color: AppColors.lightPrimary,
                    ),
                    child: ValueListenableBuilder(
                      valueListenable: _lastPattern,
                      builder:
                          (context, pattern, _) => DotGrid(
                            selectedIndices:
                                pattern ?? List.generate(9, (i) => i),
                            spacing: constraints.maxWidth / 12,
                          ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            ValueListenableBuilder(
              valueListenable: _text,
              builder:
                  (context, text, _) => ValueListenableBuilder(
                    valueListenable: _textColor,
                    builder:
                        (context, textColor, _) => Text(
                          text,
                          style: TextStyle(color: textColor),
                          textAlign: TextAlign.center,
                        ),
                  ),
            ),
            const SizedBox(height: 24),
            FractionallySizedBox(
              widthFactor: 0.7,
              child: PatternLock(
                width: 3,
                height: 3,
                cellBuilder:
                    (ctx, ind, anim) => LayoutBuilder(
                      builder: (context, constraints) {
                        final cellSize = constraints.maxHeight;
                        final innerCellSize = cellSize / 2.8;
                        final padding = cellSize / 8.0;
                        return Container(
                          margin: EdgeInsets.all(padding),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(
                              Radius.circular(cellSize / 2),
                            ),
                            color: Color.lerp(
                              Colors.white,
                              AppColors.lightPrimary,
                              anim,
                            ),
                            border: Border.all(color: _greyDD),
                          ),
                          child: Center(
                            child: Container(
                              width: innerCellSize,
                              height: innerCellSize,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(innerCellSize / 2),
                                ),
                                color:
                                    Color.lerp(
                                      Colors.white,
                                      AppColors.primary,
                                      anim,
                                    )!,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                linkPainter: const PatternLockLinkColorPainter(
                  color: AppColors.primary,
                  width: 4,
                ),
                onEntered: (pattern) {
                  if (pattern.length < 4) {
                    _text.value = t.localAuth.pattern.error.fourDotsRequired;
                    _textColor.value = AppColors.red;
                    return;
                  }
                  final currentPattern = List<int>.from(pattern);
                  final lastPattern = _lastPattern.value;
                  if (lastPattern != null) {
                    // this is the second time that input pattern
                    if (lastPattern.equals(currentPattern)) {
                      showToast(
                        t.common.sthEnabled(name: t.localAuth.pattern.self),
                      );
                      Navigator.of(context).pop(currentPattern);
                    } else {
                      _text.value = t.localAuth.pattern.error.mismatch;
                      _textColor.value = AppColors.red;
                    }
                  } else {
                    // this is the first time that input pattern
                    _text.value = t.localAuth.pattern.tips.drawAgain;
                    _textColor.value = Colors.black;
                    // save the first pattern
                    _lastPattern.value = currentPattern;
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PatternLockPage extends ConsumerStatefulWidget {
  const PatternLockPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PatternLockPageState();
}

class _PatternLockPageState extends ConsumerState<PatternLockPage> {
  static const maxRetryCount = 5;
  static const lockDuration = Duration(minutes: 5);
  final _text = ValueNotifier('');
  final _remainingTimes = ValueNotifier(maxRetryCount);
  final _countdownProvider = countdownProvider('AppLock');

  @override
  void initState() {
    super.initState();
    // NOTE: authenticate in the first time only
    _tryToAuthenticateLocally();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(meProvider).valueOrNull;
    final patternEnabled = ref.watch(localAuthPatternEnabledProvider);
    final systemEnabled =
        ref.watch(localAuthSystemEnabledProvider).valueOrNull ?? false;
    final remainingDuration = ref.watch(_countdownProvider);
    if (remainingDuration == null) {
      _remainingTimes.value = maxRetryCount;
      _text.value = '';
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: const SizedBox.shrink(),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CustomerServicePage(),
                ),
              );
            },
            icon: Image.asset('assets/customer_service.png', width: 18),
            label: Text(
              t.customerService.nickName,
              style: const TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [OvalAvatar(avatar: me?.avatar, width: 60, height: 60)],
            ),
            const SizedBox(height: 24),
            Text(
              t.common.sbHello(name: me?.nickname ?? ''),
              style: Theme.of(context).textTheme.labelMedium!.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (patternEnabled) ...[
              Text(t.localAuth.pattern.use, textAlign: TextAlign.center),
              const SizedBox(height: 48),
              FractionallySizedBox(widthFactor: 0.7, child: _pattern()),
              const SizedBox(height: 24),
              if (remainingDuration != null)
                Text(
                  t.localAuth.pattern.error.locked(
                    time: remainingDuration.formatted(),
                  ),
                  style: const TextStyle(color: AppColors.red),
                  textAlign: TextAlign.center,
                )
              else
                ValueListenableBuilder(
                  valueListenable: _text,
                  builder:
                      (context, text, _) => Text(
                        text,
                        style: const TextStyle(color: AppColors.red),
                        textAlign: TextAlign.center,
                      ),
                ),
            ] else if (systemEnabled) ...[
              Text(t.localAuth.self, textAlign: TextAlign.center),
              Expanded(
                child: Container(
                  alignment: const Alignment(0, -0.2),
                  child: TextButton(
                    onPressed: () => authenticateLocally(ref),
                    style: ButtonStyle(
                      overlayColor: WidgetStateColor.resolveWith(
                        (states) => Colors.transparent,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LottieBuilder.asset(
                          'assets/local_auth.json',
                          width: 160,
                          height: 160,
                        ),
                        Text(
                          t.localAuth.clickToAuth,
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 40),
        child: TextButton(
          onPressed: () {
            showAppSheet(context, builder: (_) => const LocalAuthSheet());
          },
          child: Text(
            t.localAuth.others,
            style: Theme.of(
              context,
            ).textTheme.labelLarge!.copyWith(color: AppColors.primary),
          ),
        ),
      ),
    );
  }

  Widget _pattern() => ValueListenableBuilder(
    valueListenable: _remainingTimes,
    builder:
        (context, remainingTimes, _) => AbsorbPointer(
          absorbing: remainingTimes == 0,
          child: PatternLock(
            width: 3,
            height: 3,
            cellBuilder:
                (ctx, ind, anim) => LayoutBuilder(
                  builder: (context, constraints) {
                    final cellSize = constraints.maxHeight;
                    final innerCellSize = cellSize / 2.8;
                    final padding = cellSize / 8.0;
                    return remainingTimes == 0
                        ? Container(
                          margin: EdgeInsets.all(padding),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(
                              Radius.circular(cellSize / 2),
                            ),
                            color: _greyDD,
                          ),
                        )
                        : Container(
                          margin: EdgeInsets.all(padding),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(
                              Radius.circular(cellSize / 2),
                            ),
                            color: Color.lerp(
                              Colors.white,
                              AppColors.lightPrimary,
                              anim,
                            ),
                            border: Border.all(color: _greyDD),
                          ),
                          child: Center(
                            child: Container(
                              width: innerCellSize,
                              height: innerCellSize,
                              // color: Colors.blue,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(innerCellSize / 2),
                                ),
                                color:
                                    Color.lerp(
                                      Colors.white,
                                      AppColors.primary,
                                      anim,
                                    )!,
                              ),
                            ),
                          ),
                        );
                  },
                ),
            linkPainter: const PatternLockLinkColorPainter(
              color: AppColors.primary,
              width: 4,
            ),
            onEntered: (pattern) {
              final savedPattern =
                  ref.read(sharedPrefsProvider).localAuthPattern!;
              if (savedPattern.equals(pattern)) {
                unlockScreen();
                // ref.read(meProvider.notifier).checkAppUpdate();
              } else {
                _remainingTimes.value--;
                _text.value = t.localAuth.pattern.error.remaining(
                  times: _remainingTimes.value,
                );
                if (_remainingTimes.value == 0) {
                  //start countdown
                  ref.read(_countdownProvider.notifier).start(lockDuration);
                }
              }
            },
          ),
        ),
  );

  void _tryToAuthenticateLocally() {
    Future(() async {
      final systemEnabled = await ref.read(
        localAuthSystemEnabledProvider.future,
      );
      if (systemEnabled) {
        // auth only in the first time that lock screen shows
        authenticateLocally(ref);
      }
    });
  }
}
