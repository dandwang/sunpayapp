import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/dio.dart';
import '../utils/overlays.dart';

/// 图片验证成功后, 自动发送验证码
///
/// [telNo] 手机号
/// [telCode] 区号
///
/// 如果请求成功, 返回 true , 其它返回null或false
Future<bool?> startSMSVerify(
  BuildContext context, {
  required String telNo,
  required String telCode,
}) async {
  return showGeneralDialog(
    context: context,
    barrierLabel: 'Dismiss',
    barrierDismissible: true,
    pageBuilder: (context, _, _) => _ImageAuthWidget(telCode, telNo),
  );
}

/// 图片素材
class _AuthImages {
  _AuthImages({required this.bg, required this.temp, required this.seqNo});

  factory _AuthImages.from(Map object) {
    final bg = _AuthImage(
      bytes: base64Decode(object['backgroundImage']),
      height: object['backgroundImageHeight'],
      width: object['backgroundImageWidth'],
    );
    final temp = _AuthImage(
      bytes: base64Decode(object['templateImage']),
      height: object['templateImageHeight'],
      width: object['templateImageWidth'],
    );
    return _AuthImages(bg: bg, temp: temp, seqNo: object['seqNo']);
  }

  final _AuthImage bg;
  final _AuthImage temp;
  final String seqNo;
}

/// 图片
class _AuthImage {
  _AuthImage({required this.bytes, required this.height, required this.width});

  final Uint8List bytes;
  final int height;
  final int width;
}

class _ImageAuthWidget extends ConsumerStatefulWidget {
  const _ImageAuthWidget(this.telCode, this.telNo);
  final String telNo;
  final String telCode;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _ImageAuthWidgetState();
}

class _ImageAuthWidgetState extends ConsumerState<_ImageAuthWidget> {
  _AuthImages? authImages;
  String? errMsg;
  final ratio = 602 / 362;

  double slideValue = 0;
  Alignment align = Alignment.centerLeft;
  DateTime? startDate;
  final List<(double, int)> records = [];

  /// 验证中
  bool isVerifying = false;
  String? vErrMsg;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => onRequestAuthImages());
  }

  /// 获取图片素材
  Future<void> onRequestAuthImages() async {
    try {
      final dio = ref.watch(dioProvider);
      final response = await dio.get('/security/slider/generate');
      authImages = _AuthImages.from(response.data['data']);
    } catch (e) {
      errMsg = '$e';
    }
    if (mounted) {
      setState(() {
        vErrMsg = null;
      });
    }
  }

  /// 获取验证码
  Future<void> onRequestSMSCode() async {
    try {
      final range = authImages!.bg.width - authImages!.temp.width;
      final trackInfo = records
          .map(
            (e) => {'relativeTime': e.$2, 'x': (range * e.$1).toInt(), 'y': 0},
          )
          .toList();
      final body = {
        'mobileArea': widget.telCode,
        'mobileNo': widget.telNo,
        'sliderVerifyReq': {'seqNo': authImages!.seqNo, 'trackInfo': trackInfo},
      };
      await ref.read(apiGetSmsCodeProvider(body).future);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on DioException catch (e) {
      if (!mounted) {
        Navigator.of(context).pop(false);
        return;
      }

      if ([
        'M10001', // 消息不存在
        'M10002', // 消息通道不可用
        'M10003', // 您今日短信验证次数超过上限，如有问题，请联系客服
        'M10004', // 不支持的消息通道
        'M10005', // 短信发送过于频繁，请1分钟后再次尝试
        'M10006', // 验证码发送失败，请稍候再试
        'M10007', // 发送目标转换失败
        'M10008', // 模板不存在
        'M10009', // 必须设置发送目标
        'M10010', // 未分配的消息通道
        'M10011', // 消息通道未启用
        'M10012', // 消息通道未配置发送范围
        'M10013', // 手机号码格式错误
        'M10014', // 不支持的地区或运营商
        'M10015', // 发送目标类型不合法
        'M10016', // 邮箱格式错误
        'M10017', // 部分消息发送失败
        'M10018', // 消息发送失败
        'M10019', // 消息推送失败
        'M10020', // 消息模板解析失败
        'M10021', // USPEEDO模板ID不存在
        'M20001', // 发送目标不存在
      ].contains(e.response?.data['code'])) {
        debugPrint('e.response: ${e.response}');
        Navigator.of(context).pop(true);
        if (e.message != null) showToast(e.message!);
        return;
      }

      setState(() {
        errMsg = null;
        vErrMsg = '${e.message}';
        authImages = null;
        isVerifying = false;
        slideValue = 0;
        align = Alignment.centerLeft;
      });
      Future.delayed(const Duration(seconds: 1), onRequestAuthImages);
    }
  }

  /// 刷新
  void onRefresh() {
    if (mounted) {
      setState(() {
        errMsg = null;
      });
      onRequestAuthImages();
    }
  }

  /// 开始滑动
  void onStartSliding(double value) {
    startDate = DateTime.now();
    records.clear();
    records.add((0, 0));
  }

  /// 滑动
  void onSliding(double value) {
    final now = DateTime.now();
    final deltaTime =
        now.millisecondsSinceEpoch - startDate!.millisecondsSinceEpoch;
    records.add((value, deltaTime));
    setState(() {
      slideValue = value;
      align = Alignment(-1 + 2 * value, 0);
    });
  }

  /// 滑动结束
  void onEndSlide(double value) {
    setState(() {
      isVerifying = true;
    });
    onRequestSMSCode();
  }

  @override
  Widget build(BuildContext context) {
    final titleTextView = Container(
      constraints: const BoxConstraints(minHeight: 50),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: Text(
          t.smsVerify.slideToComplete,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );

    Widget imageView;
    if (authImages == null && errMsg == null) {
      imageView = ColoredBox(
        color: Colors.grey.shade300,
        child: const Center(child: CupertinoActivityIndicator()),
      );
    } else if (errMsg != null) {
      imageView = ColoredBox(
        color: Colors.grey.shade300,
        child: Center(
          child: IconButton(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
          ),
        ),
      );
    } else {
      imageView = Container(
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          image: DecorationImage(image: MemoryImage(authImages!.bg.bytes)),
        ),
        child: Align(
          alignment: align,
          child: Image.memory(authImages!.temp.bytes),
        ),
      );
    }

    final disabledSlide = isVerifying || authImages == null;
    Widget contentView = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        titleTextView,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AspectRatio(aspectRatio: ratio, child: imageView),
        ),
        Container(
          height: 35,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            vErrMsg ?? '',
            style: const TextStyle(color: Colors.red, fontSize: 12),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Slider(
          value: slideValue,
          onChangeStart: disabledSlide ? null : onStartSliding,
          onChanged: disabledSlide ? null : onSliding,
          onChangeEnd: disabledSlide ? null : onEndSlide,
        ),
        const SizedBox(height: 20),
      ],
    );

    contentView = Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
      ),
      foregroundDecoration: isVerifying
          ? BoxDecoration(
              color: Colors.white60,
              borderRadius: BorderRadius.circular(5),
            )
          : null,
      child: contentView,
    );

    return Material(
      type: MaterialType.transparency,
      child: Center(child: contentView),
    );
  }
}
