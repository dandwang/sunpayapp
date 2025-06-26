import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/utils/constants.dart';

class Avatar extends ConsumerWidget {
  final String? avatar;
  final BoxFit fit;
  final double? width;
  final double? height;
  const Avatar({
    super.key,
    this.avatar,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return avatar?.isNotEmpty ?? false
        ? CachedNetworkImage(
          imageUrl: avatar!,
          width: width,
          height: height,
          fit: fit,
        )
        : Image.asset(
          '$assetPath/avatar_placeholder.png',
          width: width,
          height: height,
          fit: fit,
        );
  }
}

class OvalAvatar extends StatelessWidget {
  final String? avatar;
  final BoxFit fit;
  final double? width;
  final double? height;
  const OvalAvatar({
    super.key,
    this.avatar,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) => ClipOval(
    child: Avatar(avatar: avatar, width: width, height: height, fit: fit),
  );
}
