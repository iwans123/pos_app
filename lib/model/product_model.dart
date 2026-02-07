import 'dart:convert';

// Fungsi helper untuk mengubah JSON string menjadi List<Item>
List<Item> itemFromJson(String str) =>
    List<Item>.from(json.decode(str).map((x) => Item.fromJson(x)));

class Item {
  final int id;
  final String kode;
  final String item; // Ini nama produk
  final String? partNumber;
  final String? category;
  final int retail; // Ini harga produk

  Item({
    required this.id,
    required this.kode,
    required this.item,
    this.partNumber,
    this.category,
    required this.retail,
  });

  // Factory untuk mapping dari JSON Laravel
  factory Item.fromJson(Map<String, dynamic> json) => Item(
    id: json["id"],
    kode: json["kode"],
    item: json["item"],
    partNumber: json["part_number"],
    category: json["category"],
    retail: json["retail"] ?? 0,
  );
}
