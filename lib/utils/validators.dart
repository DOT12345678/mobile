String? validateRequired(String? v, [String label = 'Энэ талбарыг']) =>
    (v == null || v.trim().isEmpty) ? '$label бөглөнө үү' : null;

String? validateEmail(String? v) {
  final e = (v ?? '').trim();
  if (e.isEmpty) return 'Имэйл хаягаа оруулна уу';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
    return 'Имэйл буруу форматтай';
  }
  return null;
}

String? validatePhone(String? v) {
  final p = (v ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
  if (p.isEmpty) return 'Утасны дугаар оруулна уу';
  if (!RegExp(r'^\+?\d{8,15}$').hasMatch(p)) {
    return 'Утасны дугаар буруу форматтай';
  }
  return null;
}

String? validatePassword(String? v) {
  final p = v ?? '';
  if (p.length < 8) return 'Хамгийн багадаа 8 тэмдэгт';
  if (!RegExp(r'\d').hasMatch(p)) return 'Дор хаяж нэг тоо оруулна уу';
  if (!RegExp(r'\p{L}', unicode: true).hasMatch(p)) {
    return 'Дор хаяж нэг үсэг оруулна уу';
  }
  if (p.contains(' ')) return 'Хоосон зай оруулж болохгүй';
  return null;
}

String? validateNewPassword(String? v) => validatePassword(v);
