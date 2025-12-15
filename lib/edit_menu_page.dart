import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EditMenuPage extends StatefulWidget {
  final Map menu;

  const EditMenuPage({super.key, required this.menu});

  @override
  State<EditMenuPage> createState() => _EditMenuPageState();
}

class _EditMenuPageState extends State<EditMenuPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController namaController;
  late TextEditingController deskripsiController;
  late TextEditingController hargaController;
  late TextEditingController stokController;

  String kategori = 'Snack';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    namaController =
        TextEditingController(text: widget.menu['nama_menu']);
    deskripsiController =
        TextEditingController(text: widget.menu['deskripsi']);
    hargaController =
        TextEditingController(text: widget.menu['harga'].toString());
    stokController =
        TextEditingController(text: widget.menu['stok'].toString());
    kategori = widget.menu['kategori'];
  }

  Future<void> updateMenu() async {
    setState(() => isLoading = true);

    final response = await http.put(
      Uri.parse("http://127.0.0.1:8000/api/menu/${widget.menu['id']}"),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'nama_menu': namaController.text,
        'deskripsi': deskripsiController.text,
        'harga': double.parse(hargaController.text).toInt(),
        'stok': double.parse(stokController.text).toInt(),
        'kategori': kategori,
      }),
    );

    setState(() => isLoading = false);

    if (response.statusCode == 200) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal update menu")),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Menu")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: "Nama Menu",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: deskripsiController,
                decoration: const InputDecoration(
                  labelText: "Deskripsi",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: hargaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Harga",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: stokController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Stok",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                value: kategori,
                decoration: const InputDecoration(
                  labelText: "Kategori",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Snack', child: Text('Snack')),
                  DropdownMenuItem(value: 'Makanan', child: Text('Makanan')),
                  DropdownMenuItem(value: 'Kopi', child: Text('Kopi')),
                ],
                onChanged: (v) => setState(() => kategori = v!),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: isLoading ? null : updateMenu,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Update Menu"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
