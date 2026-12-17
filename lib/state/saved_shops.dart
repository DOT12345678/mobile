import 'package:flutter/foundation.dart';

/// Хадгалсан засварын газруудын id множество.
final savedShopIds = ValueNotifier<Set<String>>({});

void toggleSavedShop(String id) {
  final next = {...savedShopIds.value};
  if (!next.add(id)) next.remove(id);
  savedShopIds.value = next;
}
