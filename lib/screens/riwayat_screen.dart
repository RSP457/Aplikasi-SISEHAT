import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("User belum login")));
    }

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text("Hasil Skrining"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Row(
                  children: [
                    Icon(Icons.history, color: Colors.green),
                    SizedBox(width: 10),
                    Text(
                      "Riwayat Terakhir Skrining",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('hasil_skrining')
                        .where('uid', isEqualTo: user.uid)
                        .orderBy('tanggal', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text("Belum ada riwayat skrining"),
                        );
                      }

                      return ListView.builder(
                        itemCount: snapshot.data!.docs.length,
                        itemBuilder: (context, index) {
                          var data =
                              snapshot.data!.docs[index].data()
                                  as Map<String, dynamic>;
                          DateTime tanggal = (data['tanggal'] as Timestamp)
                              .toDate();
                          String formattedDate = DateFormat(
                            'dd MMMM yyyy, HH:mm',
                          ).format(tanggal);

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.medical_services,
                                        color: _warnaKategori(data['kategori']),
                                      ),

                                      const SizedBox(width: 10),

                                      Expanded(
                                        child: Text(
                                          data['parameter'],
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),

                                      Text(
                                        formattedDate,
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  Text(
                                    "Hasil : ${data['hasil']} ${data['satuan']}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    "Kategori : ${data['kategori']}",
                                    style: TextStyle(
                                      color: _warnaKategori(data['kategori']),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    "Nilai Normal : ${data['nilaiNormal']}",
                                    style: const TextStyle(color: Colors.grey),
                                  ),

                                  const Divider(height: 20),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      OutlinedButton.icon(
                                        icon: const Icon(Icons.edit),
                                        label: const Text("Edit"),
                                        onPressed: () {
                                          _showEditDialog(
                                            context,
                                            snapshot.data!.docs[index].id,
                                            data,
                                          );
                                        },
                                      ),

                                      const SizedBox(width: 10),

                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                        ),
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.white,
                                        ),
                                        label: const Text(
                                          "Hapus",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                        onPressed: () {
                                          _hapusData(
                                            context,
                                            snapshot.data!.docs[index].id,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Color _warnaKategori(String kategori) {
    switch (kategori) {
      case "Normal":
        return Colors.green;

      case "Tinggi":
        return Colors.red;

      case "Rendah":
        return Colors.orange;

      case "Diabetes":
        return Colors.deepOrange;

      default:
        return Colors.blue;
    }
  }

  static void _showEditDialog(
    BuildContext context,
    String docId,
    Map<String, dynamic> data,
  ) {
    TextEditingController hasilController = TextEditingController(
      text: data['hasil'].toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Hasil Skrining"),
          content: TextField(
            controller: hasilController,
            decoration: const InputDecoration(labelText: "Hasil"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('hasil_skrining')
                    .doc(docId)
                    .update({'hasil': hasilController.text});

                Navigator.pop(context);
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  static void _hapusData(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Hapus Data"),
          content: const Text(
            "Apakah Anda yakin ingin menghapus data skrining ini?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('hasil_skrining')
                    .doc(docId)
                    .delete();

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Data berhasil dihapus")),
                );
              },
              child: const Text("Hapus"),
            ),
          ],
        );
      },
    );
  }
}
