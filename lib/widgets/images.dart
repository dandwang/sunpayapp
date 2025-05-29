import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class UriImage extends StatelessWidget {
  final String? uri;
  final double? size;
  final BoxFit? fit;

  const UriImage(this.uri, {super.key, this.size, this.fit});

  @override
  Widget build(BuildContext context) {
    if (uri == null) return const SizedBox.shrink();
    final isRemote = Uri.tryParse(uri!)?.hasScheme ?? false;
    return isRemote
        ? CachedNetworkImage(
          imageUrl: uri!,
          width: size,
          height: size,
          fit: fit,
          errorWidget: (_, __, ___) => SizedBox(width: size, height: size),
        )
        : Image.asset(uri!, width: size, height: size, fit: fit);
  }
}
