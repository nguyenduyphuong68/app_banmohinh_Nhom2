extension IntX on int {
  String get vnd => toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => "${m[1]}.") + " đ";
}
