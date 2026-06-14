import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ImtScreen extends StatefulWidget {
  const ImtScreen({super.key});

  @override
  State<ImtScreen> createState() => _ImtScreenState();
}

class _ImtScreenState extends State<ImtScreen> {
  final TextEditingController beratController = TextEditingController();
  final TextEditingController tinggiController = TextEditingController();

  double? hasilImt;
  String kategori = "-";

  void hitungIMT() {
    double berat = double.tryParse(beratController.text) ?? 0;
    double tinggi = (double.tryParse(tinggiController.text) ?? 0) / 100;

    if (berat <= 0 || tinggi <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Masukkan berat dan tinggi badan yang valid"),
        ),
      );
      return;
    }

    double imt = berat / (tinggi * tinggi);

    String hasilKategori;

    if (imt < 18.5) {
      hasilKategori = "Kurus";
    } else if (imt < 25) {
      hasilKategori = "Normal";
    } else if (imt < 30) {
      hasilKategori = "Gemuk";
    } else {
      hasilKategori = "Obesitas";
    }

    setState(() {
      hasilImt = imt;
      kategori = hasilKategori;
    });
  }

  Future<void> simpanRiwayat() async {
    if (hasilImt == null) return;

    try {
      await FirebaseFirestore.instance.collection('hasil_skrining').add({
        'uid': FirebaseAuth.instance.currentUser!.uid,
        'parameter': 'IMT',
        'hasil': double.parse(hasilImt!.toStringAsFixed(1)),
        'nilaiNormal': '18.5 - 24.9',
        'satuan': 'kg/m²',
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
      case "Kurus":
        return Colors.orange;
      case "Gemuk":
        return Colors.deepOrange;
      case "Obesitas":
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
        title: const Text("Pemeriksaan IMT"),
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
                  Icon(Icons.monitor_weight, color: Colors.white, size: 70),
                  SizedBox(height: 10),
                  Text(
                    "Indeks Massa Tubuh (IMT)",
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
                      controller: beratController,
                      keyboardType: TextInputType.number,

                      decoration: InputDecoration(
                        labelText: "Berat Badan (kg)",
                        prefixIcon: const Icon(Icons.fitness_center),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: tinggiController,
                      keyboardType: TextInputType.number,

                      decoration: InputDecoration(
                        labelText: "Tinggi Badan (cm)",
                        prefixIcon: const Icon(Icons.height),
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
                        onPressed: hitungIMT,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),

                        child: const Text(
                          "Hitung IMT",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (hasilImt != null)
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
                        hasilImt!.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),

                      const SizedBox(height: 10),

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
