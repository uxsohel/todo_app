class Validators {
  Validators._();

  static String? required(String? v, String name) =>
      (v == null || v.trim().isEmpty) ? '$name is required' : null;
}
