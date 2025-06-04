import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/me.dart';

class Avatar extends ConsumerWidget {
  final BoxFit fit;
  const Avatar({super.key, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    return me?.avatar?.isNotEmpty ?? false
        ? CachedNetworkImage(imageUrl: me!.avatar!, fit: fit)
        : Image.asset('assets/avatar_placeholder.png', fit: fit);
  }
}
