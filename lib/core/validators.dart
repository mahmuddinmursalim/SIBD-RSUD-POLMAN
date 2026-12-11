final _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
final _phonePattern = RegExp(r'^[0-9+\-\s]{9,18}$');

String? validateRequired(String? value, [String label = 'Kolom ini']) {
  if (value == null || value.trim().isEmpty) return '$label wajib diisi.';
  return null;
}

String? validateEmail(String? value) {
  final required = validateRequired(value, 'Email');
  if (required != null) return required;
  if (!_emailPattern.hasMatch(value!.trim())) {
    return 'Format email tidak valid, contoh: nama@rsudpolman.go.id';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Kata sandi wajib diisi.';
  if (value.length < 6) return 'Kata sandi minimal 6 karakter.';
  return null;
}

String? validatePhone(String? value) {
  final required = validateRequired(value, 'Nomor HP');
  if (required != null) return required;
  if (!_phonePattern.hasMatch(value!.trim())) {
    return 'Nomor HP tidak valid (9–18 digit).';
  }
  return null;
}
