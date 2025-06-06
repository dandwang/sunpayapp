import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';

class Avatar extends ConsumerWidget {
  final User? user;
  final BoxFit fit;
  const Avatar({super.key, this.user, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return user?.avatar?.isNotEmpty ?? false
        ? CachedNetworkImage(imageUrl: user!.avatar!, fit: fit)
        : Image.asset('assets/avatar_placeholder.png', fit: fit);
  }
}
