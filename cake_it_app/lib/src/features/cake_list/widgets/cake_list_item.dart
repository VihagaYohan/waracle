import 'package:flutter/material.dart';

// models
import 'package:cake_it_app/src/data/models/cake.dart';
import 'package:cake_it_app/src/features/cake_detail/view/cake_details_view.dart';

class CakeListItem extends StatelessWidget {
  final Cake cake;

  const CakeListItem({
    super.key,
    required this.cake,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Hero(
          tag: 'cake-image-${cake.title}',
          child: CircleAvatar(
            backgroundImage: ResizeImage(
              NetworkImage(cake.imageUrl),
              width: 80,
              height: 80,
            ),
            onBackgroundImageError: (_, __) {},
            child: cake.imageUrl.isEmpty ? const Icon(Icons.cake) : null,
          )),
      title: Text(cake.title),
      subtitle:
          Text(cake.description, maxLines: 2, overflow: TextOverflow.ellipsis),
      onTap: () {
        Navigator.pushNamed(context, CakeDetailView.routeName,
            arguments: cake.toJson());
      },
    );
  }
}
