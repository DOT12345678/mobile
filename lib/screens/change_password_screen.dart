import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../state/auth_service.dart';
import '../theme/app_colors.dart';
import '../utils/validators.dart';
import '../widgets/password_field.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_next.text != _confirm.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Шинэ нууц үг таарахгүй байна')),
      );
      return;
    }
    setState(() => _loading = true);
    final ok = await auth.changePassword(_current.text, _next.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Нууц үг солигдлоо')));
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Одоогийн нууц үг буруу байна')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Нууц үг солих')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        PasswordField(
          controller: _current,
          label: 'Одоогийн нууц үг',
          validator: (v) => (v == null || v.isEmpty) ? 'Оруулна уу' : null,
        ),
        const SizedBox(height: 14),
        PasswordField(
          controller: _next,
          label: 'Шинэ нууц үг',
          validator: validateNewPassword,
          helperText: 'Хамгийн багадаа 8 тэмдэгт, 1 тоо, 1 үсэг',
        ),
        const SizedBox(height: 14),
        PasswordField(
          controller: _confirm,
          label: 'Шинэ нууц үг давтах',
          validator: (v) => v != _next.text ? 'Таарахгүй байна' : null,
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                )
              : const Text('Солих'),
        ),
      ],
    ),
  );
}
