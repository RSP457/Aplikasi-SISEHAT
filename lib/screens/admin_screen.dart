import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';

import 'kelola_user_screen.dart';
import 'login_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  Map<String, dynamic>? userData;

  String namaAdmin = "";
  String umurAdmin = "";
  bool isLoading = true;
  int totalUser = 0;
  int totalAdmin = 0;
  int totalSkrining = 0;

  int imtNormal = 0;
  int imtKurus = 0;
  int imtOverweight = 0;
  int gulaNormal = 0;
  int gulaTinggi = 0;
  int kolestrolNormal = 0;
  int kolestrolTinggi = 0;
  int asamUratNormal = 0;
  int asamUratTinggi = 0;
  int tekananNormal = 0;
  int tekananTinggi = 0;

  @override
  void initState() {
    super.initState();
    loadData();
    loadGrafikIMT();
    loadGrafikGulaDarah();
    loadGrafikKolesterol();
    loadGrafikAsamUrat();
    loadGrafikTekanan();
    getAdminData();
  }

  Future<void> getAdminData() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        setState(() {
          userData = doc.data() as Map<String, dynamic>;
          namaAdmin = userData!['nama'] ?? '';
          umurAdmin = userData!['umur'] ?? 0;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> loadData() async {
    final users = await FirebaseFirestore.instance.collection('users').get();

    final admins = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'admin')
        .get();

    final skrining = await FirebaseFirestore.instance
        .collection('hasil_skrining')
        .get();

    if (!mounted) return;

    setState(() {
      totalUser = users.docs.length;
      totalAdmin = admins.docs.length;
      totalSkrining = skrining.docs.length;
    });
  }

  Future<void> loadGrafikIMT() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('hasil_skrining')
        .where('parameter', isEqualTo: 'IMT')
        .get();

    int normal = 0;
    int kurus = 0;
    int overweight = 0;

    for (var doc in snapshot.docs) {
      final data = doc.data();

      String kategori = (data['kategori'] ?? '').toString();

      if (kategori == 'Normal') {
        normal++;
      } else if (kategori == 'Kurus') {
        kurus++;
      } else {
        overweight++;
      }
    }

    if (!mounted) return;

    setState(() {
      imtNormal = normal;
      imtKurus = kurus;
      imtOverweight = overweight;
    });
  }

  Future<void> loadGrafikGulaDarah() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('hasil_skrining')
        .where('parameter', isEqualTo: 'Gula Darah')
        .get();

    int normal = 0;
    int tinggi = 0;

    for (var doc in snapshot.docs) {
      double nilai = double.tryParse(doc['hasil'].toString()) ?? 0;

      if (nilai <= 140) {
        normal++;
      } else {
        tinggi++;
      }
    }

    setState(() {
      gulaNormal = normal;
      gulaTinggi = tinggi;
    });
  }

  Future<void> loadGrafikKolesterol() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('hasil_skrining')
        .where('parameter', isEqualTo: 'Kolesterol')
        .get();

    int normal = 0;
    int tinggi = 0;

    for (var doc in snapshot.docs) {
      double nilai = double.tryParse(doc['hasil'].toString()) ?? 0;

      if (nilai < 200) {
        normal++;
      } else {
        tinggi++;
      }
    }

    setState(() {
      kolestrolNormal = normal;
      kolestrolTinggi = tinggi;
    });
  }

  Future<void> loadGrafikAsamUrat() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('hasil_skrining')
        .where('parameter', isEqualTo: 'Asam Urat')
        .get();

    int normal = 0;
    int tinggi = 0;

    for (var doc in snapshot.docs) {
      double nilai = double.tryParse(doc['hasil'].toString()) ?? 0;

      if (nilai <= 7) {
        normal++;
      } else {
        tinggi++;
      }
    }

    setState(() {
      asamUratNormal = normal;
      asamUratTinggi = tinggi;
    });
  }

  Future<void> loadGrafikTekanan() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('hasil_skrining')
        .where('parameter', isEqualTo: 'Tekanan Darah')
        .get();

    int normal = 0;
    int tinggi = 0;

    for (var doc in snapshot.docs) {
      String hasil = doc['hasil'].toString();

      double sistolik = double.tryParse(hasil.split('/')[0]) ?? 0;

      if (sistolik <= 120) {
        normal++;
      } else {
        tinggi++;
      }
    }

    setState(() {
      tekananNormal = normal;
      tekananTinggi = tinggi;
    });
  }

  Widget infoCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 35, color: color),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }

  Widget grafikIMT() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Persentase IMT Masyarakat",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 250,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 45,
                sections: [
                  PieChartSectionData(
                    value: imtNormal.toDouble(),
                    color: Colors.green,
                    title: "Normal\n$imtNormal",
                    radius: 75,
                  ),
                  PieChartSectionData(
                    value: imtKurus.toDouble(),
                    color: Colors.orange,
                    title: "Kurus\n$imtKurus",
                    radius: 75,
                  ),
                  PieChartSectionData(
                    value: imtOverweight.toDouble(),
                    color: Colors.red,
                    title: "Over\n$imtOverweight",
                    radius: 75,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget grafikKategori(String title, int normal, int tinggi) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 250,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 40,
                sectionsSpace: 2,
                sections: [
                  PieChartSectionData(
                    value: normal.toDouble(),
                    color: Colors.green,
                    title: "Normal\n$normal",
                    radius: 70,
                  ),
                  PieChartSectionData(
                    value: tinggi.toDouble(),
                    color: Colors.red,
                    title: "Tinggi\n$tinggi",
                    radius: 70,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7F9),

      appBar: AppBar(
        backgroundColor: Colors.green,
        centerTitle: true,
        title: const Text(
          "ADMIN SISEHAT",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          await loadData();
          await loadGrafikIMT();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Colors.green, Color(0xff66BB6A)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Hallo $namaAdmin 👋",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Text(
                    "Admin RW 04",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),

                  Text(
                    "Umur : $umurAdmin Tahun",
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                infoCard(
                  "User",
                  totalUser.toString(),
                  Icons.people,
                  Colors.blue,
                ),
                infoCard(
                  "Admin",
                  totalAdmin.toString(),
                  Icons.admin_panel_settings,
                  Colors.orange,
                ),
              ],
            ),

            Row(
              children: [
                infoCard(
                  "Skrining",
                  totalSkrining.toString(),
                  Icons.monitor_heart,
                  Colors.red,
                ),
                infoCard(
                  "Aktif",
                  totalUser.toString(),
                  Icons.check_circle,
                  Colors.green,
                ),
              ],
            ),

            const SizedBox(height: 20),

            grafikIMT(),
            const SizedBox(height: 20),

            grafikKategori("Gula Darah", gulaNormal, gulaTinggi),

            const SizedBox(height: 20),

            grafikKategori("Kolesterol", kolestrolNormal, kolestrolTinggi),

            const SizedBox(height: 20),

            grafikKategori("Asam Urat", asamUratNormal, asamUratTinggi),

            const SizedBox(height: 20),

            grafikKategori("Tekanan Darah", tekananNormal, tekananTinggi),
            ElevatedButton.icon(
              icon: const Icon(Icons.people),
              label: const Text("Kelola User"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const KelolaUserScreen()),
                );
              },
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text("Logout"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: logout,
            ),
          ],
        ),
      ),
    );
  }
}
