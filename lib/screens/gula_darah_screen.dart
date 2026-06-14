import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GulaDarahScreen extends StatefulWidget {
  const GulaDarahScreen({super.key});

  @override
  State<GulaDarahScreen> createState() => _GulaDarahScreenState();
}

class _GulaDarahScreenState extends State<GulaDarahScreen> {
  final TextEditingController gulaController = TextEditingController();

  double? hasil;
  String kategori = "-";

  void cekGulaDarah() {
    double gula = double.tryParse(gulaController.text) ?? 0;

    if (gula <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Masukkan nilai gula darah yang valid")),
      );
      return;
    }

    String hasilKategori;

    if (gula < 70) {
      hasilKategori = "Rendah";
    } else if (gula <= 140) {
      hasilKategori = "Normal";
    } else if (gula <= 199) {
      hasilKategori = "Prediabetes";
    } else {
      hasilKategori = "Diabetes";
    }

    setState(() {
      hasil = gula;
      kategori = hasilKategori;
    });
  }

  Future<void> simpanRiwayat() async {
    if (hasil == null) return;

    try {
      await FirebaseFirestore.instance.collection('hasil_skrining').add({
        'uid': FirebaseAuth.instance.currentUser!.uid,
        'parameter': 'Gula Darah',
        'hasil': hasil,
        'nilaiNormal': '70 - 140',
        'satuan': 'mg/dL',
        'kategori': kategori,
        'tanggal': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Data berhasil disimpan"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal menyimpan: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color warnaKategori() {
    switch (kategori) {
      case "Normal":
        return Colors.green;
      case "Rendah":
        return Colors.orange;
      case "Prediabetes":
        return Colors.deepOrange;
      case "Diabetes":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text("Pemeriksaan Gula Darah"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xff2E7D32), Color(0xff66BB6A)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),

              child: const Column(
                children: [
                  Icon(Icons.bloodtype, color: Colors.white, size: 70),
                  SizedBox(height: 10),
                  Text(
                    "Pemeriksaan Gula Darah",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  children: [
                    TextField(
                      controller: gulaController,
                      keyboardType: TextInputType.number,

                      decoration: InputDecoration(
                        labelText: "Masukkan Gula Darah (mg/dL)",
                        prefixIcon: const Icon(Icons.bloodtype),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 50,

                      child: ElevatedButton(
                        onPressed: cekGulaDarah,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),

                        child: const Text(
                          "Cek Gula Darah",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (hasil != null)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    children: [
                      const Text(
                        "Hasil Pemeriksaan",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        "${hasil!.toStringAsFixed(0)} mg/dL",
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),

                        decoration: BoxDecoration(
                          color: warnaKategori(),
                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: Text(
                          kategori,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 50,

                        child: ElevatedButton.icon(
                          onPressed: simpanRiwayat,
                          icon: const Icon(Icons.save, color: Colors.white),
                          label: const Text(
                            "Simpan ke Riwayat",
                            style: TextStyle(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
