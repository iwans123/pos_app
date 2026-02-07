import 'package:flutter/material.dart';
import 'package:pos_test/api/api_provider.dart';
import 'package:pos_test/model/product_model.dart';
import '../printer_service.dart';

class PosPage extends StatefulWidget {
  const PosPage({super.key});

  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  final PrinterService _printerService = PrinterService();
  final ApiProvider apiProvider = ApiProvider();

  // Keranjang tetap menggunakan Map untuk fleksibilitas qty
  List<Map<String, dynamic>> cart = [];

  // TOTAL HARGA
  int get totalHarga =>
      cart.fold(0, (sum, item) => sum + (item['price'] * item['qty'] as int));

  // FUNGSI TAMBAH KE KERANJANG
  void addToCart(Item product) {
    setState(() {
      int index = cart.indexWhere((item) => item['id'] == product.id);

      if (index != -1) {
        cart[index]['qty']++;
      } else {
        cart.add({
          "id": product.id,
          "name": product.item,
          "price": product.retail,
          "qty": 1,
        });
      }
    });
  }

  // FUNGSI KURANGI DARI KERANJANG
  void removeFromCart(int id) {
    setState(() {
      int index = cart.indexWhere((item) => item['id'] == id);
      if (index != -1) {
        if (cart[index]['qty'] > 1) {
          cart[index]['qty']--;
        } else {
          cart.removeAt(index);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // ================= BAGIAN KIRI: MENU PRODUK =================
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Menu Produk",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: FutureBuilder<List<Item>>(
                      future: apiProvider.getItems(),
                      builder: (context, snapshot) {
                        // STATE: LOADING
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        // STATE: ERROR
                        if (snapshot.hasError) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  size: 48,
                                  color: Colors.red,
                                ),
                                Text("Terjadi kesalahan: ${snapshot.error}"),
                              ],
                            ),
                          );
                        }

                        // STATE: SUCCESS
                        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                          final items = snapshot.data!;
                          return GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 0.85,
                                ),
                            itemCount: items.length,
                            itemBuilder: (context, index) =>
                                _buildProductCard(items[index]),
                          );
                        }

                        return const Center(
                          child: Text("Tidak ada produk tersedia"),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ================= BAGIAN KANAN: KERANJANG =================
          Container(
            width: 400,
            color: Colors.grey[50],
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  "Detail Pesanan",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: cart.isEmpty
                      ? const Center(child: Text("Keranjang kosong"))
                      : ListView.builder(
                          itemCount: cart.length,
                          itemBuilder: (context, index) {
                            final item = cart[index];
                            return _buildCartItem(item);
                          },
                        ),
                ),
                const Divider(),
                _priceRow("Total Bayar", "Rp $totalHarga"),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: cart.isEmpty ? null : _showPaymentDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[900],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "PROSES PEMBAYARAN",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Item product) {
    return InkWell(
      onTap: () => addToCart(product),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue[50],
              radius: 30,
              child: const Icon(Icons.inventory_2, color: Colors.blue),
            ),
            const SizedBox(height: 12),
            Text(
              product.item,
              style: const TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            Text(
              product.category ?? "Produk",
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              "Rp ${product.retail}",
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                color: Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        item['name'],
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text("Rp ${item['price']} x ${item['qty']}"),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () => removeFromCart(item['id']),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text("${item['qty']}"),
          IconButton(
            onPressed: () {
              // Re-map back to object logic or simpler, call a dedicated increment
              setState(() => item['qty']++);
            },
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ],
    );
  }

  // NOTE: Fungsi _showPaymentDialog dan _qtyButton tetap sama dengan kode Anda sebelumnya.
  // Pastikan Anda memanggil Navigator.pop(context) saat selesai transaksi.
  // void _showPaymentDialog() {
  //   /* Gunakan fungsi dialog dari kode Anda sebelumnya */
  // }

  // Fungsi untuk menampilkan Modal Pembayaran

  void _showPaymentDialog() {
    TextEditingController moneyController = TextEditingController();

    int kembalian = 0;

    bool isPaidEnough = false;

    showDialog(
      context: context,

      barrierDismissible: false,

      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              // Menggunakan Dialog standar agar lebih fleksibel
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              child: Container(
                width: 400, // Memberi lebar pasti agar tidak goyang

                padding: const EdgeInsets.all(24),

                // --- INI KUNCINYA: Membungkus dengan SingleChildScrollView ---
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // Mengikuti tinggi konten

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        "Pembayaran",

                        style: TextStyle(
                          fontSize: 22,

                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Text(
                        "Total Tagihan:",

                        style: TextStyle(color: Colors.grey[600]),
                      ),

                      Text(
                        "Rp $totalHarga",

                        style: const TextStyle(
                          fontSize: 28,

                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Divider(height: 40),

                      TextField(
                        controller: moneyController,

                        autofocus: true,

                        keyboardType: TextInputType.number,

                        decoration: InputDecoration(
                          labelText: "Uang Diterima",

                          prefixText: "Rp ",

                          border: const OutlineInputBorder(),

                          errorText:
                              (moneyController.text.isNotEmpty && !isPaidEnough)
                              ? "Uang kurang"
                              : null,
                        ),

                        onChanged: (value) {
                          setModalState(() {
                            int inputUser = int.tryParse(value) ?? 0;

                            kembalian = inputUser - totalHarga;

                            isPaidEnough = inputUser >= totalHarga;
                          });
                        },
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Kembalian:",

                        style: TextStyle(color: Colors.grey),
                      ),

                      Text(
                        "Rp ${kembalian < 0 ? 0 : kembalian}",

                        style: TextStyle(
                          fontSize: 24,

                          fontWeight: FontWeight.bold,

                          color: isPaidEnough ? Colors.green : Colors.red,
                        ),
                      ),

                      const SizedBox(height: 30),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,

                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),

                            child: const Text("Batal"),
                          ),

                          const SizedBox(width: 8),

                          ElevatedButton(
                            onPressed: isPaidEnough
                                ? () async {
                                    // 1. Definisikan variabel tepat sebelum digunakan

                                    // Pastikan 'cart' adalah List<Map<String, dynamic>> yang kamu gunakan

                                    final List<Map<String, dynamic>>
                                    itemsToPrint = List.from(cart);

                                    final int finalTotal = totalHarga;

                                    try {
                                      // 2. Tutup dialog dulu agar UI tidak berat

                                      Navigator.pop(context);

                                      // 3. Panggil fungsi cetak

                                      // Pastikan _printerService sudah di-inisialisasi di atas

                                      await _printerService.printReceipt(
                                        itemsToPrint,

                                        finalTotal,
                                      );

                                      // 4. Feedback & Reset

                                      _showSuccessSnack();

                                      setState(() {
                                        cart.clear();
                                      });
                                    } catch (e) {
                                      // Tangani jika ada error saat proses cetak

                                      debugPrint("Gagal mencetak: $e");
                                    }
                                  }
                                : null,

                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                            ),

                            child: const Text(
                              "Selesaikan & Cetak Struk",

                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSuccessSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Pembayaran Berhasil!"),

        backgroundColor: Colors.green,

        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
