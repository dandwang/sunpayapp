import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:photo_view/photo_view.dart';

import '../i18n/strings.g.dart';
import '../models/kyc.dart';
import '../providers/apis.dart';
import '../providers/kyc.dart';
import '../providers/me.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../widgets/buttons.dart';
import '../widgets/overlays.dart';
import '../widgets/sheets.dart';
import '../widgets/texts.dart';
import '../widgets/views.dart';
import '/widgets/scaffolds.dart';
import '../common/regular_expressions.dart';

/// 图片大小限制
const _kb = 1024;
const _mb = 1024 * _kb;

void showKycAuth(BuildContext context) {
  context.pushNamed(AppRoute.kyc.name);
}

/// KYC认证入口
class KycPage extends ConsumerStatefulWidget {
  final bool? shouldPopup;
  const KycPage({super.key, this.shouldPopup});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _KycPageState();
}

class _KycPageState extends ConsumerState<KycPage> {
  @override
  void initState() {
    super.initState();
    if (widget.shouldPopup ?? false) {
      /// show popup only when status is [KycStatus.none]
      ref.listenManual(kycDataProvider, (_, data) {
        final value = data.value;
        if (value != null && value.status == KycStatus.none) {
          _showPopup();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(t.kyc.title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            spacing: 15,
            children: [_KysStatus(), _KycEquityComparison()],
          ),
        ),
      ),
    );
  }

  Future<void> _showPopup() async {
    final confirmed = await showAppDialog(
      context: context,
      dissmissible: false,
      closable: false,
      titleText: t.common.tips,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/kyc_none.png'),
          const SizedBox(height: 4),
          Text(
            t.kyc.continueAfterKyc,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(t.kyc.requestAfterKyc),
        ],
      ),
      confirmButtonText: t.kyc.go,
    );
    if (!mounted) return;
    if (confirmed ?? false) {
      context.pushNamed(AppRoute.kycAuth.name);
    }
  }
}

class _KysStatus extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    final kycData = ref.watch(kycDataProvider);
    ref.listen(kycDataProvider, (_, asyncKycData) {
      if (asyncKycData.value case final data?) {
        final kycLevel = data.status == KycStatus.succeed ? 1 : 0;
        ref.read(meProvider.notifier).setKycLevel(kycLevel);
      }
    });
    final kycStatusText = switch (kycData) {
      AsyncValue(isLoading: true) => const CupertinoActivityIndicator(),
      AsyncData(:final value) => switch (value.status!) {
        KycStatus.succeed => Text(
          value.status!.label,
          style: textStyle?.copyWith(color: AppColors.primary),
        ),
        KycStatus.none => Row(
          children: [
            Text(
              value.status!.label,
              style: textStyle?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.primary,
              size: 18,
            ),
          ],
        ),
        _ => Text(
          value.status!.label,
          style: textStyle?.copyWith(color: AppColors.primary),
        ),
      },
      _ => IconButton(
        onPressed: () {
          ref.invalidate(kycDataProvider);
          ref.read(meProvider.notifier).reload();
        },
        icon: const Icon(Icons.refresh, size: 18),
      ),
    };
    final double paddingRight = switch (kycData) {
      AsyncValue(isLoading: true) => 16,
      AsyncData() => 16,
      _ => 8,
    };

    final child = Column(
      spacing: 10,
      children: [
        Row(
          spacing: 5,
          children: [
            Image.asset('assets/kyc_safe.png'),
            Text(
              t.kyc.safeTitle,
              style: textStyle?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Container(
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.greyEE),
          ),
          padding: EdgeInsets.only(left: 16, right: paddingRight),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(t.kyc.statusText, style: textStyle),
              kycStatusText,
            ],
          ),
        ),
      ],
    );
    final contentView = switch (kycData) {
      AsyncData(:final value) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(context, value),
        child: child,
      ),
      _ => child,
    };

    final hintText = switch (kycData) {
      AsyncData(:final value) => switch (value.status ?? KycStatus.none) {
        KycStatus.none => t.kyc.hintText,
        _ => t.kyc.hintText,
      },
      _ => null,
    };
    return Column(
      spacing: 15,
      children: [
        contentView,
        if (hintText != null) MultilinedText(text: hintText, style: textStyle),
      ],
    );
  }

  void onTap(BuildContext context, KycData data) {
    context.pushNamed(AppRoute.kycAuth.name);
    return;
    switch (data.status) {
      case KycStatus.audit:
        _showKycAuthStatus(
          context: context,
          statusText: data.status!.label,
          statusAssetName: 'kyc_audit.png',
          buttonLabel: t.common.ok,
        );
        break;
      case KycStatus.failed:
        _showKycAuthStatus(
          context: context,
          statusText: data.status!.label,
          statusAssetName: 'kyc_failed.png',
          buttonLabel: t.kyc.reauth,
          onPressedButton: () => context.pushNamed(AppRoute.kycAuth.name),
        );
        break;
      case KycStatus.none:
        context.pushNamed(AppRoute.kycAuth.name);
        break;
      default:
    }
  }
}

class _KycEquityComparison extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const greyLine = Divider(
      thickness: 0,
      indent: 10,
      endIndent: 10,
      color: AppColors.greyC5,
    );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 57,
            child: Center(
              child: Text(
                t.kyc.benefitComparsion,
                style: textTheme.titleMedium?.copyWith(color: Colors.white),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _ComparisonTile(
                  leading: t.kyc.benefit,
                  middle: t.kyc.status.granted,
                  trailing: t.kyc.status.none,
                ),
                greyLine,
                _ComparisonTile(
                  leading: t.kyc.benefits.transfer,
                  middle: Image.asset('assets/checked.png'),
                  trailing: '--',
                ),
                greyLine,
                _ComparisonTile(
                  leading: t.kyc.benefits.bkBank,
                  middle: Image.asset('assets/checked.png'),
                  trailing: '--',
                ),
                greyLine,
                _ComparisonTile(
                  leading: t.kyc.benefits.bkWallet,
                  middle: Image.asset('assets/checked.png'),
                  trailing: '--',
                ),
                greyLine,
                _ComparisonTile(
                  leading: t.kyc.benefits.exchange,
                  middle: Image.asset('assets/checked.png'),
                  trailing: '--',
                ),
                greyLine,
                _ComparisonTile(
                  leading: t.kyc.benefits.charge,
                  middle: Image.asset('assets/checked.png'),
                  trailing: '--',
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonTile extends StatelessWidget {
  const _ComparisonTile({
    required this.leading,
    required this.middle,
    required this.trailing,
  });
  final String leading;
  final Object middle;
  final Object trailing;

  @override
  Widget build(BuildContext context) {
    TextStyle? textStyle = Theme.of(context).textTheme.bodyMedium;
    if (middle is! Widget) {
      textStyle = textStyle?.copyWith(color: AppColors.grey8F);
    }
    final child = Row(
      children: [
        Expanded(
          child: Center(
            child: Text(leading, style: textStyle, textAlign: TextAlign.center),
          ),
        ),
        Expanded(
          child: Center(
            child: middle is Widget
                ? middle as Widget
                : Text(middle.toString(), style: textStyle),
          ),
        ),
        Expanded(
          child: Center(
            child: trailing is Widget
                ? trailing as Widget
                : Text(trailing.toString(), style: textStyle),
          ),
        ),
      ],
    );
    return Container(
      constraints: const BoxConstraints(minHeight: 55),
      padding: const EdgeInsets.only(left: 5),
      child: child,
    );
  }
}

class KycAuthPage extends ConsumerStatefulWidget {
  const KycAuthPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _KycAuthPageState();
}

class _KycAuthPageState extends ConsumerState<KycAuthPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final kycData = ref.watch(kycDataProvider).value;
    final contentView = SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Image.asset('assets/kyc_none.png'),
          Text(
            t.kyc.completeSelf,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(t.kyc.completeSelfHintText, style: textTheme.bodyMedium),
          const SizedBox(height: 15),
          Column(
            children: [
              _LastNameInput(initValue: kycData?.lastName),
              _FirstNameInput(initValue: kycData?.firstName),
              _CardTypeSelector(initValue: kycData?.cardType),
              const SizedBox(height: 20),
              _CardNoInput(initValue: kycData?.cardNumber),
              const SizedBox(height: 20),
              const _NextStep(),
              const SizedBox(height: 34),
            ],
          ),
        ],
      ),
    );
    return AppScaffold(
      appBar: ScaffoldAppBar(
        title: Text(t.kyc.title),
        automaticallyImplyLeading: false,
        leading: BackButton(
          onPressed: () {
            ref.invalidate(kycImagesProvider(kycData?.images));
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SafeArea(child: contentView),
    );
  }
}

class _FirstNameInput extends ConsumerWidget {
  const _FirstNameInput({this.initValue});
  final String? initValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(kycFirstNameErrorProvider);
    return TextInputView(
      title: t.kyc.firstName,
      placeholder: t.kyc.pFirstName,
      maxLength: 255,
      errorText: error,
      controller: ref.watch(kycFirstNameProvider(initValue)),
      onChanged: (_) {
        if (error != null) {
          ref.invalidate(kycFirstNameErrorProvider);
        }
      },
    );
  }
}

class _LastNameInput extends ConsumerWidget {
  const _LastNameInput({this.initValue});
  final String? initValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(kycLastNameErrorProvider);
    return TextInputView(
      title: t.kyc.lastName,
      placeholder: t.kyc.pLastName,
      maxLength: 255,
      errorText: error,
      controller: ref.watch(kycLastNameProvider(initValue)),
      onChanged: (_) {
        if (error != null) {
          ref.invalidate(kycLastNameErrorProvider);
        }
      },
    );
  }
}

class _CardTypeSelector extends ConsumerWidget {
  const _CardTypeSelector({this.initValue});
  final KycCardType? initValue;

  void onSelect(WidgetRef ref) async {
    final cardType = await showAppSheet<KycCardType>(
      ref.context,
      builder: (_) {
        return _CardTypePickerView();
      },
    );
    final kycData = ref.read(kycDataProvider).value;
    final previous = ref.read(kycCardProvider(initValue));
    if (cardType != null && cardType != previous) {
      ref.read(kycCardNumberProvider(kycData?.cardNumber).notifier).set('');
      ref
          .read(kycImagesProvider(kycData?.images).notifier)
          .clear();
      ref.read(kycCardProvider(initValue).notifier).set(cardType);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardType = ref.watch(kycCardProvider(initValue));
    return SelectorView(
      // title: t.kyc.cardType,
      titleWidget: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 25),
        child: Text.rich(
          TextSpan(
            text: t.kyc.cardType,
            children: [
              TextSpan(
                text: ' ${t.kyc.passportHints}',
                style: TextStyle(color: AppColors.primary, fontSize: 12),
              ),
            ],
          ),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
      placeholder: t.kyc.pCardType,
      value: cardType?.label,
      onTap: () => onSelect(ref),
    );
  }
}

class _CardNoInput extends ConsumerWidget {
  const _CardNoInput({this.initValue});
  final String? initValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(kycCardNumberErrorProvider);
    return TextInputView(
      title: t.kyc.cardNumber,
      placeholder: t.kyc.pCardNo,
      controller: ref.watch(kycCardNumberProvider(initValue)),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
      ],
      errorText: error,
      onChanged: (_) {
        if (error != null) {
          ref.invalidate(kycCardNumberErrorProvider);
        }
      },
    );
  }
}

class _NextStep extends ConsumerWidget {
  const _NextStep();

  bool canNext(WidgetRef ref, KycData? kycData) {
    final lastName = ref.read(kycLastNameProvider(kycData?.lastName)).text;
    final firstName = ref.read(kycFirstNameProvider(kycData?.firstName)).text;
    final cardNumber = ref.read(kycCardNumberProvider(kycData?.cardNumber)).text;
    bool canNext = true;
    try {
      checkPersonName(lastName);
    } catch (e) {
      canNext = false;
      ref.read(kycLastNameErrorProvider.notifier).set('$e');
    }
    try {
      checkPersonName(firstName);
    } catch (e) {
      canNext = false;
      ref.read(kycFirstNameErrorProvider.notifier).set('$e');
    }
    if (cardNumber.isEmpty) {
      canNext = false;
      ref
          .read(kycCardNumberErrorProvider.notifier)
          .set(t.error.input.canNotBeEmpty);
    }
    return canNext;
  }

  /// 检测失败时抛出异常, 异常包含错误信息
  void checkPersonName(String name) {
    if (name.isEmpty) {
      throw t.error.input.canNotBeEmpty;
    }
    const twoSpaces = '  ';
    if (name.trim().contains(twoSpaces)) {
      throw t.error.input.onlyOneSpaceBetweenWords;
    }
    if (!regexKhmerLetters.hasMatch(name) &&
        !regexEnglishLetters.hasMatch(name)) {
      throw t.error.input.onlyEnglishOrKhmer;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kycData = ref.watch(kycDataProvider).value;
    return StateButton(
      label: t.common.next,
      state: .enabled,
      onPressed: () {
        if (canNext(ref, kycData)) {
          context.pushNamed(AppRoute.kycCardImages.name);
        }
      },
    );
  }
}

class KycCardImagesPage extends ConsumerWidget {
  const KycCardImagesPage({super.key});

  void showDemoImage(BuildContext context, {required String assetName}) {
    showGeneralDialog(
      context: context,
      pageBuilder: (context, _, _) {
        return Scaffold(
          appBar: AppBar(
            leading: const CloseButton(
              color: Colors.white,
            ),
            backgroundColor: Colors.black,
          ),
          backgroundColor: Colors.black,
          body: PhotoView(
            imageProvider: AssetImage(assetName),
            maxScale: PhotoViewComputedScale.contained * 2,
            minScale: PhotoViewComputedScale.contained,
            backgroundDecoration: const BoxDecoration(color: Colors.black),
            onTapUp: (_, _, _) {
              Navigator.of(context).pop();
            },
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(36),
              child: Text(
                t.kyc.handledImageDesc,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTitle({
    required String assetName,
    required String title,
    bool showDemo = false,
    VoidCallback? onPressedDemoButton,
  }) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(3)
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            spacing: 5,
            children: [
              Image.asset(assetName),
              Text(title),
            ],
          ),
          if (showDemo)
            InkWell(
              onTap: onPressedDemoButton,
              child: Text(
                t.costOfLiving.demo,
                style: TextStyle(fontWeight: .bold, color: AppColors.primary),
              ),
            )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kycData = ref.read(kycDataProvider).value;
    final textTheme = Theme.of(context).textTheme;
    final cardType = ref.watch(kycCardProvider(kycData?.cardType));
    final cardTitle = switch (cardType) {
      .passport => t.kyc.uploadPassportTitle,
      _ => t.kyc.uploadIdTitle,
    };
    final contentView = SingleChildScrollView(
      child: Column(
        spacing: 26,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(
            assetName: 'assets/kyc_header_card.png',
            title: cardTitle,
          ),
          if (cardType == KycCardType.passport) _UploadPassportImage(),
          if (cardType == KycCardType.id) _UploadIdImages(),
          _buildTitle(
            assetName: 'assets/kyc_header_card2.png',
            title: t.kyc.uploadHoldIdCard,
            showDemo: true,
            onPressedDemoButton: () {
              final assetName = switch (cardType) {
                .id => 'assets/kyc_idcard_demo_img.png',
                _ => 'assets/kyc_passport_demo_img.png'
              };
              showDemoImage(context, assetName: assetName);
            }
          ),
          _UploadHandheldImage(),
          const SizedBox(height: 30,),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 34),
            child: Text(
              t.kyc.limit,
              style: textTheme.bodySmall?.copyWith(
                color: const Color(0x99D92227),
              ),
            ),
          ),
        ],
      ),
    );
    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(t.kyc.title)),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20,),
            Expanded(child: contentView),
            const SizedBox(height: 20,),
            _SubmitButton(),
            const SizedBox(height: 34),
          ],
        ),
      ),
    );
  }
}

class _UploadPassportImage extends ConsumerWidget
    with _ImagePickerBuilder, _ImagePicker {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kycData = ref.read(kycDataProvider).value;
    final images = ref.watch(kycImagesProvider(kycData?.images));
    debugPrint('-----> $images');
    return GestureDetector(
      onTap: () async {
        final url = await pickImage(ref);
        if (url != null) {
          ref
              .read(kycImagesProvider(kycData?.images).notifier)
              .setImage(url, index: 0);
        }
      },
      child: buildImageContainer(
        assetName: 'upload_passport.png',
        placeholder: t.kyc.uploadHintText,
        url: images != null ? images[0] : null,
        onDelete: () {
          ref
              .read(kycImagesProvider(kycData?.images).notifier)
              .setImage(null, index: 0);
        },
      ),
    );
  }
}

class _UploadIdImages extends ConsumerWidget
    with _ImagePickerBuilder, _ImagePicker {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kycData = ref.read(kycDataProvider).value;
    final images = ref.watch(kycImagesProvider(kycData?.images));
    debugPrint('-----> $images');
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () async {
              final url = await pickImage(ref);
              if (url != null) {
                ref
                    .read(kycImagesProvider(kycData?.images).notifier)
                    .setImage(url, index: 0);
              }
            },
            child: buildImageContainer(
              twoLines: true,
              assetName: 'upload_id_front.png',
              placeholder: t.kyc.uploadIdFrontHintText,
              url: images != null ? images[0] : null,
              onDelete: () {
                ref
                    .read(kycImagesProvider(kycData?.images).notifier)
                    .setImage(null, index: 0);
              },
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () async {
              final url = await pickImage(ref);
              if (url != null) {
                ref
                    .read(kycImagesProvider(kycData?.images).notifier)
                    .setImage(url, index: 1);
              }
            },
            child: buildImageContainer(
              twoLines: true,
              assetName: 'upload_id_rear.png',
              placeholder: t.kyc.uploadIdRearHintText,
              url: images != null ? images[1] : null,
              onDelete: () {
                ref
                    .read(kycImagesProvider(kycData?.images).notifier)
                    .setImage(null, index: 1);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _UploadHandheldImage extends ConsumerWidget
    with _ImagePickerBuilder, _ImagePicker {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kycData = ref.read(kycDataProvider).value;
    final images = ref.watch(kycImagesProvider(kycData?.images));
    return GestureDetector(
      onTap: () async {
        final url = await pickImage(ref);
        if (url != null) {
          ref
              .read(kycImagesProvider(kycData?.images).notifier)
              .setImage(url, index: 2);
        }
      },
      child: buildImageContainer(
        assetName: 'upload_passport.png',
        placeholder: t.kyc.uploadHintText,
        url: images != null ? images[2] : null,
        onDelete: () {
          ref
              .read(kycImagesProvider(kycData?.images).notifier)
              .setImage(null, index: 2);
        },
      ),
    );
  }
}

class _SubmitButton extends ConsumerWidget {
  /// 提交认证资料
  void onSubmitted(WidgetRef ref) async {
    final kycData = ref.read(kycDataProvider).value;
    final firstName = ref.read(kycFirstNameProvider(kycData?.firstName)).text.trim().toUpperCase();
    final lastName = ref.read(kycLastNameProvider(kycData?.lastName)).text.trim().toUpperCase();
    final cardType = ref.read(kycCardProvider(kycData?.cardType));
    final cardNo = ref.read(kycCardNumberProvider(kycData?.cardNumber)).text;
    final images = ref.read(kycImagesProvider(kycData?.images));
    final data = KycData(
      firstName: firstName,
      lastName: lastName,
      cardType: cardType!,
      cardNumber: cardNo,
      frontImage: images![0],
      rearImage: images[1],
      handheldImage: images[2]
    );
    try {
      showOverlay(const LoadingIndicatorOverlay(indicator: Indicator.pacman));
      final userData = data.toJson();
      await ref.read(submitKycAuthProvider(userData).future);
      ref.invalidate(kycDataProvider);
      ref.invalidate(kycImagesProvider(kycData?.images));
      ref.read(meProvider.notifier).reload();
      hideOverlay();
      if (!ref.context.mounted) return;
      await _showKycAuthStatus(
        context: ref.context,
        statusText: KycStatus.audit.label,
        statusAssetName: 'kyc_audit.png',
        buttonLabel: t.common.ok,
      );
      if (!ref.context.mounted) return;
      Navigator.of(ref.context).pop();
      Navigator.of(ref.context).pop();
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideOverlay();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kycData = ref.read(kycDataProvider).value;
    final images = ref.watch(kycImagesProvider(kycData?.images));
    final cardType = ref.read(kycCardProvider(kycData?.cardType));
    var state = ButtonState.disabled;
    if (images != null && images[2] != null) {
      if (cardType == .passport && images[0] != null) {
        state = .enabled;
      }
      if (cardType == .id && images[0] != null && images[1] != null) {
        state = .enabled;
      }
    }
    return StateButton(
      label: t.common.submit,
      state: state,
      onPressed: () => onSubmitted(ref),
    );
  }
}

mixin _ImagePickerBuilder {
  Widget buildImageContainer({
    required String assetName,
    required String placeholder,
    String? url,
    required VoidCallback onDelete,
    bool twoLines = false,
  }) {
    BoxBorder? border;
    if (url != null) {
      border = Border.all(
        color: AppColors.greyBB,
        strokeAlign: BorderSide.strokeAlignOutside,
      );
    }
    BorderRadius? borderRadius;
    if (url != null) {
      borderRadius = BorderRadius.circular(12);
    }
    DecorationImage? decorationImage;
    if (url == null) {
      decorationImage = DecorationImage(image: AssetImage('assets/$assetName'));
    }
    Widget? image;
    if (url != null) {
      image = Image.network(url, fit: BoxFit.cover);
    }

    Widget child = Container(
      width: double.infinity,
      height: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: border,
        image: decorationImage,
        borderRadius: borderRadius,
      ),
      child: image,
    );
    if (url != null) {
      child = Stack(
        alignment: const Alignment(0.9, -0.9),
        children: [
          child,
          buildCloseButton(onTap: onDelete),
        ],
      );
    } else {
      Widget text = Text(placeholder, textAlign: TextAlign.center, maxLines: 2);
      child = Stack(
        alignment: Alignment(0, twoLines ? 0.55 : 0.35),
        children: [
          child,
          text,
        ],
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: twoLines ? 16 : 57,
        vertical: twoLines ? 10 : 0,
      ),
      child: AspectRatio(aspectRatio: 261 / 166, child: child),
    );
  }

  Widget buildCloseButton({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: const Color(0xFFE5EAEF),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Image.asset('assets/kyc_delete.png'),
      ),
    );
  }
}

mixin _ImagePicker {
  Future<ImageSource?> pickSource(BuildContext context) async {
    return await showAppSheet<ImageSource>(
      context,
      builder: (_) {
        return _ImageSourcePickerView();
      },
    );
  }

  Future<String?> pickImage(WidgetRef ref) async {
    final source = await pickSource(ref.context);
    if (source == null) {
      return null;
    }
    final image = await ImagePicker().pickImage(source: source);
    if (image != null) {
      final bytes = await image.readAsBytes();
      if (bytes.length > 10 * _mb) {
        showToast(t.kyc.limitSize(size: '10M'));
        return null;
      }
      try {
        showOverlay(const LoadingIndicatorOverlay(indicator: Indicator.pacman));
        final provider = apiUploadFileProvider(file: File(image.path));
        return await ref.read(provider.future);
      } catch (e) {
        showErrorToast(e);
      } finally {
        hideOverlay();
      }
    }
    return null;
  }
}

Future<void> _showKycAuthStatus({
  required BuildContext context,
  required String statusText,
  required String statusAssetName,
  required String buttonLabel,
  VoidCallback? onPressedButton,
}) async {
  await showModalBottomSheet(
    context: context,
    isDismissible: true,
    isScrollControlled: false,
    builder: (context) {
      final child = Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Column(
                children: [
                  AppBar(
                    centerTitle: true,
                    automaticallyImplyLeading: false,
                    title: Text(statusText),
                    backgroundColor: AppColors.background,
                    actions: const [CloseButton(), SizedBox(width: 5)],
                  ),
                  const SizedBox(height: 30),
                  Image.asset('assets/$statusAssetName'),
                  const SizedBox(height: 30),
                  StateButton(
                    label: buttonLabel,
                    state: ButtonState.enabled,
                    onPressed: () {
                      Navigator.of(context).pop();
                      onPressedButton?.call();
                    },
                  ),
                  const SizedBox(height: 34),
                ],
              ),
            ),
          ],
        ),
      );
      return SafeArea(child: child);
    },
  );
}

class _CardTypePickerView extends StatelessWidget {
  Widget buildTile(String text, {required VoidCallback onTap}) {
    Widget child = Container(
      height: 58,
      decoration: const BoxDecoration(color: Colors.white),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(fontSize: 15, color: AppColors.text),
        ),
      ),
    );
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          title: Text(t.kyc.cardType),
          actions: const [CloseButton(), SizedBox(width: 5)],
        ),
        const SizedBox(height: 1),
        ListTile(
          title: Text(t.kyc.idCard),
          onTap: () {
            Navigator.of(context).pop(KycCardType.id);
          },
        ),
        ListTile(
          title: Text(t.kyc.passport),
          subtitle: Text(
            t.kyc.passportHints,
            style: TextStyle(color: AppColors.primary),
          ),
          onTap: () {
            Navigator.of(context).pop(KycCardType.passport);
          },
        ),
        const SheetBottom(),
      ],
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        // color: AppColors.greyF5,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: child,
    );
  }
}

class _ImageSourcePickerView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Widget child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppBar(
          automaticallyImplyLeading: false,
          title: Text(t.common.select),
          actions: const [CloseButton(), SizedBox(width: 5)],
        ),
        ListTile(
          tileColor: Colors.white,
          leading: Image.asset('assets/image_source_camera.png'),
          title: Text(t.kyc.takePhoto),
          onTap: () {
            Navigator.of(context).pop(ImageSource.camera);
          },
        ),
        ListTile(
          tileColor: Colors.white,
          leading: Image.asset('assets/image_source_gallery.png'),
          title: Text(t.kyc.gallery),
          onTap: () {
            Navigator.of(context).pop(ImageSource.gallery);
          },
        ),
        const SheetBottom(),
      ],
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: child,
    );
  }
}
