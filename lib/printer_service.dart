import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';

class PrinterService {
  Future<void> printReceipt(List<Map<String, dynamic>> items, int total) async {
    bool isConnected = await PrintBluetoothThermal.connectionStatus;
    if (isConnected) {
      List<int> bytes = await _generateReceiptBytes(items, total);
      await PrintBluetoothThermal.writeBytes(bytes);
    }
  }

  String formatNominal(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  Future<List<int>> _generateReceiptBytes(
    List<Map<String, dynamic>> items,
    int total,
  ) async {
    final profile = await CapabilityProfile.load();
    // Pastikan PaperSize diatur ke mm58
    final generator = Generator(PaperSize.mm58, profile);
    List<int> bytes = [];

    // --- HEADER ---
    bytes += generator.text(
      "SUMBER UTOMO",
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
      ),
    );

    bytes += generator.text(
      "Jl. Jatirejo",
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.text(
      " Glagahagung Purwoharjo",
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.text(
      "Telp: 0813-3632-3380",
      styles: const PosStyles(align: PosAlign.center),
    );

    // Garis pembatas yang pas untuk 32 karakter
    bytes += generator.text(
      "--------------------------------",
      // styles: const PosStyles(align: PosAlign.center),
    );

    // --- ITEM LIST ---
    for (var item in items) {
      String name = item['name'].toString();
      String qty = item['qty'].toString();
      int unitPrice = item['price'] as int; // Harga per satuan
      int subtotal = unitPrice * (item['qty'] as int); // Total per item

      String unitPriceStr = formatNominal(unitPrice);
      String subtotalStr = formatNominal(subtotal);

      // 1. Baris Pertama: Nama Barang (Rata Kiri)
      bytes += generator.text(
        name,
        styles: const PosStyles(align: PosAlign.left, bold: false),
      );

      // 2. Baris Kedua: Detail (Qty x Harga) dan Subtotal
      // Kita bagi kolom: 7 untuk detail qty, 5 untuk subtotal (Total 12)
      bytes += generator.row([
        PosColumn(
          text: "$qty x $unitPriceStr",
          width: 7,
          styles: const PosStyles(align: PosAlign.left),
        ),
        PosColumn(
          text: "Rp $subtotalStr ", // Tambah spasi tipis di ujung
          width: 5,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
    }

    bytes += generator.text(
      "--------------------------------",
      // styles: const PosStyles(align: PosAlign.center),
    );

    // --- TOTAL ---
    // Mengganti generator.row dengan teks manual untuk kontrol posisi lebih baik
    bytes += generator.text(
      "TOTAL: Rp ${formatNominal(total)} ",
      styles: const PosStyles(
        align: PosAlign.right,
        bold: true,
        height: PosTextSize.size1,
      ),
    );

    bytes += generator.text(
      "--------------------------------",
      // styles: const PosStyles(align: PosAlign.center),
    );

    // --- FOOTER ---
    bytes += generator.text(
      "Terima kasih atas",
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.text(
      "kunjungan anda",
      styles: const PosStyles(align: PosAlign.center),
    );

    // Feed dikurangi agar tidak terlalu panjang di bawah
    bytes += generator.feed(2);

    return bytes;
  }
}
