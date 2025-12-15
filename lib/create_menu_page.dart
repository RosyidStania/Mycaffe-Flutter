import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CreateMenuPage extends StatefulWidget {
  const CreateMenuPage({super.key});

  @override
  State<CreateMenuPage> createState() => _CreateMenuPageState();
}

class _CreateMenuPageState extends State<CreateMenuPage> {
  final _formKey = GlobalKey<FormState>();

  final namaController = TextEditingController();
  final deskripsiController = TextEditingController();
  final hargaController = TextEditingController();
  final stokController = TextEditingController();

  String kategori = 'Snack';
  bool isLoading = false;

  /// ================= SUBMIT =================
  Future<void> submitMenu() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("http://127.0.0.1:8000/api/menu"),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'nama_menu': namaController.text.trim(),
          'deskripsi': deskripsiController.text.trim(),
          'harga': double.parse(hargaController.text),
          'stok': int.parse(stokController.text),
          'kategori': kategori,
        }),
      );

      setState(() => isLoading = false);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.pop(context, true);
      }
      // 🔴 VALIDATION ERROR
      else if (response.statusCode == 422) {
        final errorData = jsonDecode(response.body);
        final errors = errorData['errors'];

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errors.values.first[0]),
          ),
        );
      }
      // 🔴 OTHER ERROR
      else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error ${response.statusCode}")),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    deskripsiController.dispose();
    hargaController.dispose();
    stokController.dispose();
    super.dispose();
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Menu"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              /// NAMA MENU
              TextFormField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: "Nama Menu",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Nama menu wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              /// DESKRIPSI
              TextFormField(
                controller: deskripsiController,
                decoration: const InputDecoration(
                  labelText: "Deskripsi",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),

              /// HARGA
              TextFormField(
                controller: hargaController,
                decoration: const InputDecoration(
                  labelText: "Harga",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return "Harga wajib diisi";
                  }
                  if (double.tryParse(v) == null) {
                    return "Harga harus angka";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              /// STOK
              TextFormField(
                controller: stokController,
                decoration: const InputDecoration(
                  labelText: "Stok",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return "Stok wajib diisi";
                  }
                  if (int.tryParse(v) == null) {
                    return "Stok harus angka bulat";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              /// KATEGORI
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
                onChanged: (v) {
                  if (v != null) setState(() => kategori = v);
                },
              ),

              const SizedBox(height: 24),

              /// BUTTON
              ElevatedButton(
                onPressed: isLoading ? null : submitMenu,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text("Simpan Menu"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
