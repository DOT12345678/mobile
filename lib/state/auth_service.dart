import 'package:flutter/foundation.dart';

import '../models/vehicle.dart';
import '../data/demo_data.dart';

class AuthService extends ChangeNotifier {
  static const defaultPassword = 'flutter123';
  bool _loggedIn = false;
  String? _email;
  String? _name;
  String _password = defaultPassword;
  final List<Vehicle> _vehicles = [];

  bool get loggedIn => _loggedIn;
  String? get email => _email;
  String? get name => _name;
  String get displayName => _name ?? _email ?? 'Хэрэглэгч';
  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);

  Future<bool> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    // Демо нэвтрэлт: ямар ч имэйл + зөв нууц үг бол нэвтэрнэ.
    _loggedIn = email.contains('@') && password == _password;
    _email = _loggedIn ? email : null;
    notifyListeners();
    return _loggedIn;
  }

  Future<bool> register(String name, String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!email.contains('@') || password.length < 8) return false;
    _loggedIn = true;
    _name = name;
    _email = email;
    _password = password;
    notifyListeners();
    return true;
  }

  Future<bool> changePassword(String current, String next) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (current != _password) return false;
    _password = next;
    notifyListeners();
    return true;
  }

  void addVehicle(String vehicleId) {
    final v = DemoData.vehicleById(vehicleId);
    if (v == null || _vehicles.any((x) => x.id == vehicleId)) return;
    _vehicles.add(v);
    notifyListeners();
  }

  void removeVehicle(String vehicleId) {
    _vehicles.removeWhere((x) => x.id == vehicleId);
    notifyListeners();
  }

  void logout() {
    _loggedIn = false;
    _email = null;
    _name = null;
    _vehicles.clear();
    notifyListeners();
  }
}

final auth = AuthService();
