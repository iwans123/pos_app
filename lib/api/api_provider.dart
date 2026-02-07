import 'package:http/http.dart' as http;
import 'package:pos_test/model/product_model.dart';
import 'dart:convert';

class ApiProvider {
  Future<List<Item>> getItems() async {
    final response = await http.get(
      // Gunakan 10.0.2.2 untuk Android Emulator, 127.0.0.1 untuk iOS/Web
      Uri.parse('http://192.168.1.8:8000/api/items'),
    );

    if (response.statusCode == 200) {
      // 1. Decode JSON string ke Map
      final Map<String, dynamic> responseBody = json.decode(response.body);

      // 2. Ambil List yang ada di dalam key 'data'
      final List<dynamic> listData = responseBody['data'];

      // 3. Ubah List dynamic menjadi List<Item>
      return listData.map((json) => Item.fromJson(json)).toList();
    } else {
      throw Exception('Gagal mengambil data dari server');
    }
  }
}
