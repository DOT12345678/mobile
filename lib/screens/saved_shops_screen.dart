import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../state/saved_shops.dart';
import '../widgets/common.dart';
import '../widgets/repair_card.dart';

/// Хадгалсан засварын газрууд.
class SavedShopsScreen extends StatelessWidget {
  const SavedShopsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Хадгалсан засварын газрууд')),
    body: ListenableBuilder(
      listenable: savedShopIds,
      builder: (context, _) {
        final saved = DemoData.shops
            .where((s) => savedShopIds.value.contains(s.id))
            .toList();
        if (saved.isEmpty) {
          return const EmptyState(
            icon: Icons.bookmark_border,
            title: 'Хадгалсан газар алга',
            subtitle: 'Засварын дэлгэрэнгүй хэсгээс хадгалах товчийг дарна уу',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: saved.length,
          itemBuilder: (context, i) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: RepairCard(shop: saved[i]),
          ),
        );
      },
    ),
  );
}
