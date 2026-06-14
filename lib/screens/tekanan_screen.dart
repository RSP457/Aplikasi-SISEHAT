import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TekananScreen extends StatefulWidget {
  const TekananScreen({super.key});

  @override
  State<TekananScreen> createState() => _TekananScreenState();
}

class _TekananScreenState extends State<TekananScreen> {
  final TextEditingController sistolikController = TextEditingController();

  final TextEditingController diastolikController = TextEditingController();

  int? sistolik;
  int? diastolik;

  String kategori = "-";

  void cekTekananDarah() {
    int sistol = int.tryParse(sistolikController.text) ?? 0;

    int diastol = int.tryParse(diastolikController.text) ?? 0;

    if (sistol <= 0 || diastol <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Masukkan tekanan darah yang valid")),
      );
      return;
    }

    String hasilKategori;

    if (sistol < 90 || diastol < 60) {
      hasilKategori = "Rendah";
    } else if (sistol < 120 && diastol < 80) {
      hasilKategori = "Normal";
    } else if (sistol < 140 || diastol < 90) {
      hasilKategori = "Prahipertensi";
    } else {
      hasilKategori = "Hipertensi";
    }

    setState(() {
      sistolik = sistol;
      diastolik = diastol;
      kategori = hasilKategori;
    });
  }

  Future<void> simpanRiwayat() async {
    if (sistolik == null || diastolik == null) return;

    try {
      await FirebaseFirestore.instance.collection('hasil_skrining').add({
        'uid': FirebaseAuth.instance.currentUser!.uid,
        'parameter': 'Tekanan Darah',
        'hasil': '$sistolik/$diastolik',
        'nilaiNormal': '90-120 / 60-80',
        'satuan': 'mmHg',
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

      case "Prahipertensi":
        return Colors.orange;

      case "Hipertensi":
        return Colors.red;

      case "Rendah":
        return Colors.blue;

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
        title: const Text("Pemeriksaan Tekanan Darah"),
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
                  Icon(Icons.monitor_heart, color: Colors.white, size: 70),
                  SizedBox(height: 10),
                  Text(
                    "Pemeriksaan Tekanan Darah",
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
                      controller: sistolikController,
                      keyboardType: TextInputType.number,

                      decoration: InputDecoration(
                        labelText: "Sistolik (mmHg)",
                        prefixIcon: const Icon(Icons.favorite),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: diastolikController,
                      keyboardType: TextInputType.number,

                      decoration: InputDecoration(
                        labelText: "Diastolik (mmHg)",
                        prefixIcon: const Icon(Icons.favorite_border),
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
                        onPressed: cekTekananDarah,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),

                        child: const Text(
                          "Cek Tekanan Darah",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (sistolik != null)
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
                        "$sistolik/$diastolik mmHg",
                        style: const TextStyle(
                          fontSize: 32,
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
