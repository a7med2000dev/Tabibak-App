import 'package:flutter/widgets.dart';

import 'l10n.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateRequired(BuildContext context, String? v) {
  if (v == null || v.trim().isEmpty) return context.t.fieldRequired;
  return null;
}

String? validateEmail(BuildContext context, String? v) {
  if (v == null || v.trim().isEmpty) return context.t.fieldRequired;
  if (!_emailPattern.hasMatch(v.trim())) return context.t.invalidEmail;
  return null;
}

// At least 8 characters with at least one number.
String? validatePassword(BuildContext context, String? v) {
  if (v == null || v.length < 8 || !RegExp(r'\d').hasMatch(v)) return context.t.passwordRule;
  return null;
}

String? validateName(BuildContext context, String? v) {
  if (v == null || v.trim().length < 3) return context.t.nameTooShort;
  return null;
}

// Optional Palestinian mobile number: 10 digits starting with 05.
String? validatePhone(BuildContext context, String? v) {
  if (v == null || v.trim().isEmpty) return null;
  final digits = v.replaceAll(RegExp(r'[\s-]'), '');
  if (!RegExp(r'^05\d{8}$').hasMatch(digits)) return context.t.phoneError;
  return null;
}

// Pure helpers used by unit tests.
bool isValidEmail(String v) => _emailPattern.hasMatch(v.trim());
bool isStrongPassword(String v) => v.length >= 8 && RegExp(r'\d').hasMatch(v);
