import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/order.dart';
import '../utils/routes.dart';

class LoadMoreTile extends StatelessWidget {
  const LoadMoreTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20.0),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }
}

class OrderTile extends StatelessWidget {
  final Order order;

  const OrderTile(this.order, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        color: Colors.blueGrey,
        width: 60,
        height: 60,
        child: CachedNetworkImage(imageUrl: order.thumbnail),
      ),
      title: Text('${order.id} ${order.title}'),
      onTap: () {
        context.pushNamed(AppRoute.orderDetail.name);
      },
    );
  }
}
