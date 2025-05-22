import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LivePage extends ConsumerWidget {
  const LivePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const imageUrl =
        'https://cdn.dummyjson.com/products/images/beauty/Essence%20Mascara%20Lash%20Princess/1.png';
    return Scaffold(
      appBar: AppBar(title: const Text('直播')),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Container(color: Colors.red, height: 10),
            // Image.network(imageUrl),
            CachedNetworkImage(
              imageUrl: imageUrl,
              placeholder: (_, _) => const Center(child: CircularProgressIndicator()),
              errorWidget: (_, _, _) => const Icon(Icons.error),
            ),
            Container(color: Colors.blue, height: 10),
            FilledButton(onPressed: () async {}, child: const Text('load image')),
          ],
        ),
      ),
    );
  }
}
