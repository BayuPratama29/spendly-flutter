import 'package:flutter/foundation.dart'; // Import ini untuk kIsWeb

class ApiService {
  // PENTING: Ganti IP di bawah ini dengan IP Address Laptop Anda.
  // Cara cek di Windows: Buka CMD -> ketik 'ipconfig' -> cari IPv4 Address
  
  static const String serverIp = "192.168.1.5"; 
  static String get baseUrl {
    if (kIsWeb) {
      return "http://localhost/spendly"; 
    } else {
      // Menggunakan IP LAN agar bisa diakses HP Fisik maupun Emulator
      return "http://$serverIp/spendly";
    }
  }

  static const Map<String, String> headers = {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };
}
