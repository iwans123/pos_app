import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:permission_handler/permission_handler.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  List<BluetoothInfo> _devices = [];
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  // Meminta izin Bluetooth & Lokasi
  void _checkPermissions() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
    _getDevices();
  }

  void _getDevices() async {
    final List<BluetoothInfo> list =
        await PrintBluetoothThermal.pairedBluetooths;
    setState(() => _devices = list);
  }

  void _connect(BluetoothInfo device) async {
    final bool result = await PrintBluetoothThermal.connect(
      macPrinterAddress: device.macAdress ?? "",
    );
    setState(() => _isConnected = result);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result ? "Terhubung ke ${device.name}" : "Gagal Terhubung",
        ),
        backgroundColor: result ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Printer Settings",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _getDevices,
            icon: const Icon(Icons.search),
            label: const Text("Scan Bluetooth Printer"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: _devices.length,
              itemBuilder: (context, index) {
                final device = _devices[index];
                return ListTile(
                  leading: const Icon(Icons.print),
                  title: Text(device.name),
                  subtitle: Text(device.macAdress),
                  onTap: () => _connect(device),
                  trailing: const Icon(Icons.chevron_right),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
