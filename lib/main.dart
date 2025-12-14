import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  List<dynamic> menuList = [];
  bool isLoading = true;

  Future<void> fetchData() async {
    final response = await http.get(
      Uri.parse("http://mycaffee.test/backend/public/api/menu"),
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);

      setState(() {
        // SESUAI STRUKTUR JSON
        menuList = jsonData['data']['data'];
        isLoading = false;
      });
    } else {
      debugPrint("Error: ${response.statusCode}");
      isLoading = false;
    }
  }

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Daftar Menu"),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: menuList.length,
                itemBuilder: (context, index) {
                  final menu = menuList[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          menu['gambar'],
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.image_not_supported,
                              size: 40,
                            );
                          },
                        ),
                      ),
                      title: Text(
                        menu['nama_menu'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Kategori: ${menu['kategori']}"),
                          Text("Harga: Rp ${formatHarga(menu['harga'])}"),
                          Text("Stok: ${menu['stok']}"),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  // FORMAT HARGA (15000.00 -> 15.000)
  String formatHarga(String harga) {
    final value = double.parse(harga).toInt();
    return value.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
  }
}
