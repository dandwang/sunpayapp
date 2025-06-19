import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/utils/constants.dart';

import '../models/user.dart';

class Avatar extends ConsumerWidget {
  final User? user;
  final BoxFit fit;
  final double? width;
  final double? height;
  const Avatar({
    super.key,
    this.user,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return user?.avatar?.isNotEmpty ?? false
        ? CachedNetworkImage(
          imageUrl: user!.avatar!,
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
  final User? user;
  final BoxFit fit;
  final double? width;
  final double? height;
  const OvalAvatar({
    super.key,
    this.user,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) => ClipOval(
    child: Avatar(user: user, width: width, height: height, fit: fit),
  );
}
