import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'homepage_screen.dart';
import 'imt_screen.dart';
import 'gula_darah_screen.dart';
import 'kolestrol_screen.dart';
import 'asam_urat_screen.dart';
import 'tekanan_screen.dart';
import 'profile_screen.dart';
import 'riwayat_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? userData;

  String nama = "";
  String umur = "";
  bool isLoading = true;
  List<FlSpot> grafikData = [];
  List<FlSpot> grafikIMT = [];
  List<FlSpot> grafikGulaDarah = [];
  List<FlSpot> grafikKolesterol = [];
  List<FlSpot> grafikAsamUrat = [];
  List<FlSpot> grafikTekanan = [];

  @override
  void initState() {
    super.initState();
    getUserData();
    getGrafikData();
  }

  Future<void> getUserData() async {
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
          nama = userData!['nama'] ?? '';
          umur = userData!['umur'] ?? 0;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> getGrafikData() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        print("USER BELUM LOGIN");
        return;
      }

      print("UID LOGIN = ${user.uid}");

      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('hasil_skrining')
          .where('uid', isEqualTo: user.uid)
          .limit(50)
          .get();

      print("JUMLAH DATA = ${snapshot.docs.length}");

      List<FlSpot> imt = [];
      List<FlSpot> gula = [];
      List<FlSpot> kolesterol = [];
      List<FlSpot> asamUrat = [];
      List<FlSpot> tekanan = [];

      int imtIndex = 0;
      int gulaIndex = 0;
      int kolesterolIndex = 0;
      int asamUratIndex = 0;
      int tekananIndex = 0;

      for (int i = 0; i < snapshot.docs.length; i++) {
        final data = snapshot.docs[i].data() as Map<String, dynamic>;

        print("DATA $i = $data");

        double nilai = 0;
        if (data['parameter'] == 'Tekanan Darah') {
          String tekanan = data['hasil'].toString();

          nilai = double.tryParse(tekanan.split('/')[0]) ?? 0;
        } else if (data['hasil'] is int) {
          nilai = (data['hasil'] as int).toDouble();
        } else if (data['hasil'] is double) {
          nilai = data['hasil'];
        } else {
          nilai = double.tryParse(data['hasil'].toString()) ?? 0;
        }

        switch (data['parameter']) {
          case 'IMT':
            imt.add(FlSpot(imtIndex.toDouble(), nilai));
            imtIndex++;
            break;

          case 'Gula Darah':
            gula.add(FlSpot(gulaIndex.toDouble(), nilai));
            gulaIndex++;
            break;

          case 'Kolesterol':
            kolesterol.add(FlSpot(kolesterolIndex.toDouble(), nilai));
            kolesterolIndex++;
            break;

          case 'Asam Urat':
            asamUrat.add(FlSpot(asamUratIndex.toDouble(), nilai));
            asamUratIndex++;
            break;

          case 'Tekanan Darah':
            tekanan.add(FlSpot(tekananIndex.toDouble(), nilai));
            tekananIndex++;
            break;
        }
      }

      print("JUMLAH IMT = ${imt.length}");
      print("JUMLAH GULA DARAH = ${gula.length}");
      print("JUMLAH KOLESTEROL = ${kolesterol.length}");
      print("JUMLAH ASAM URAT = ${asamUrat.length}");
      print("JUMLAH TEKANAN DARAH = ${tekanan.length}");

      setState(() {
        grafikIMT = imt;
        grafikGulaDarah = gula;
        grafikKolesterol = kolesterol;
        grafikAsamUrat = asamUrat;
        grafikTekanan = tekanan;
      });
    } catch (e) {
      print("ERROR GET GRAFIK DATA: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    String tanggal = DateFormat('dd MMMM yyyy').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xffF5F7F9),

      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.home, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePageScreen()),
            );
          },
        ),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "SISEHAT",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    //----------------------------------
                    // HEADER
                    //----------------------------------
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),

                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xff2E7D32), Color(0xff66BB6A)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white,

                            child: Icon(
                              Icons.person,
                              color: Colors.green,
                              size: 35,
                            ),
                          ),

                          const SizedBox(width: 15),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Halo, $nama 👋",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "Umur: $umur Tahun",
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 5),

                                Text(
                                  tanggal,
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    //----------------------------------
                    // STATUS
                    //----------------------------------
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.shade200,
                            blurRadius: 10,
                          ),
                        ],
                      ),

                      child: const Row(
                        children: [
                          Icon(
                            Icons.health_and_safety,
                            color: Colors.green,
                            size: 40,
                          ),

                          SizedBox(width: 10),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  "Status Kesehatan",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),

                                SizedBox(height: 5),

                                Text(
                                  "Baik ✅",
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Text(
                      "Grafik Hasil Skrining",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    _buildGrafik("IMT", grafikIMT),
                    const SizedBox(height: 20),

                    _buildGrafik("Gula Darah", grafikGulaDarah),
                    const SizedBox(height: 20),

                    _buildGrafik("Kolesterol", grafikKolesterol),
                    const SizedBox(height: 20),

                    _buildGrafik("Asam Urat", grafikAsamUrat),
                    const SizedBox(height: 20),

                    _buildGrafik("Tekanan Darah", grafikTekanan),

                    const SizedBox(height: 15),

                    const SizedBox(height: 20),

                    //----------------------------------
                    // MENU PEMERIKSAAN
                    //----------------------------------
                    const Text(
                      "Pemeriksaan Kesehatan",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),

                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,

                      children: [
                        menuCard(
                          context,
                          "IMT",
                          Icons.monitor_weight,
                          const ImtScreen(),
                        ),

                        menuCard(
                          context,
                          "Gula Darah",
                          Icons.bloodtype,
                          const GulaDarahScreen(),
                        ),

                        menuCard(
                          context,
                          "Kolesterol",
                          Icons.favorite,
                          const KolestrolScreen(),
                        ),

                        menuCard(
                          context,
                          "Asam Urat",
                          Icons.science,
                          const AsamUratScreen(),
                        ),

                        menuCard(
                          context,
                          "Tekanan Darah",
                          Icons.monitor_heart,
                          const TekananScreen(),
                        ),

                        menuCard(
                          context,
                          "Riwayat",
                          Icons.history,
                          const RiwayatScreen(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
            );
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RiwayatScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          }
        },
      ),
    );
  }

  Widget menuCard(
    BuildContext context,
    String title,
    IconData icon,
    Widget page,
  ) {
    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },

      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),

          boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10)],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(icon, size: 40, color: Colors.green),

            const SizedBox(height: 10),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildGrafik(String title, List<FlSpot> data) {
  if (data.isEmpty) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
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
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 15),

          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "Belum ada data skrining",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double nilaiTerakhir = data.last.y;

  double minValue = data.map((e) => e.y).reduce((a, b) => a < b ? a : b);

  double maxValue = data.map((e) => e.y).reduce((a, b) => a > b ? a : b);

  if (minValue == maxValue) {
    minValue -= 5;
    maxValue += 5;
  }

  return Container(
    margin: const EdgeInsets.only(bottom: 20),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 5),

        Text(
          "Nilai Terakhir : ${nilaiTerakhir.toStringAsFixed(1)}",
          style: TextStyle(
            color: statusColor(title, nilaiTerakhir),
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

        SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              lineTouchData: LineTouchData(enabled: true),
              minX: 0,
              maxX: (data.length - 1).toDouble(),
              minY: minValue,
              maxY: maxValue,
              gridData: FlGridData(show: true, drawVerticalLine: false),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: Colors.grey.shade300),
              ),
              titlesData: FlTitlesData(
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        "${value.toInt() + 1}",
                        style: const TextStyle(fontSize: 10),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: 2,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value.toStringAsFixed(0),
                        style: const TextStyle(fontSize: 10),
                      );
                    },
                  ),
                ),
              ),

              lineBarsData: [
                LineChartBarData(
                  spots: data,
                  isCurved: data.length > 2,
                  preventCurveOverShooting: true,
                  color: statusColor(title, data.last.y),
                  barWidth: 3,
                  dotData: FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: statusColor(title, data.last.y).withOpacity(0.15),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 15),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Text(
            _getPenjelasan(title, data),
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
        ),
      ],
    ),
  );
}

String _getPenjelasan(String title, List<FlSpot> data) {
  if (data.isEmpty) {
    return "Belum terdapat data pemeriksaan untuk ditampilkan.";
  }

  double nilai = data.last.y;

  switch (title) {
    case "IMT":
      if (nilai < 18.5) {
        return "Hasil IMT menunjukkan kategori Kurus. Disarankan meningkatkan asupan gizi seimbang.";
      } else if (nilai < 25) {
        return "Hasil IMT berada pada kategori Normal. Pertahankan pola hidup sehat.";
      } else if (nilai < 30) {
        return "Hasil IMT menunjukkan kategori Gemuk. Disarankan menjaga pola makan dan rutin berolahraga.";
      } else {
        return "Hasil IMT menunjukkan kategori Obesitas. Perlu pengelolaan berat badan yang lebih baik.";
      }

    case "Gula Darah":
      if (nilai <= 140) {
        return "Kadar gula darah masih dalam batas normal.";
      } else {
        return "Kadar gula darah melebihi batas normal dan perlu diperhatikan.";
      }

    case "Kolesterol":
      if (nilai < 200) {
        return "Kadar kolesterol berada dalam batas normal.";
      } else {
        return "Kadar kolesterol cukup tinggi dan perlu dikontrol.";
      }

    case "Asam Urat":
      if (nilai <= 7) {
        return "Kadar asam urat masih dalam batas normal.";
      } else {
        return "Kadar asam urat tinggi dan perlu menjaga pola makan.";
      }

    case "Tekanan Darah":
      if (nilai <= 120) {
        return "Tekanan darah berada pada kondisi normal.";
      } else {
        return "Tekanan darah cenderung tinggi dan perlu dipantau secara berkala.";
      }

    default:
      return "Data kesehatan berhasil ditampilkan.";
  }
}

Color statusColor(String title, double nilai) {
  switch (title) {
    case "IMT":
      if (nilai < 18.5) {
        return Colors.orange;
      } else if (nilai < 25) {
        return Colors.green;
      } else if (nilai < 30) {
        return Colors.orange;
      } else {
        return Colors.red;
      }

    case "Gula Darah":
      return nilai <= 140 ? Colors.green : Colors.red;

    case "Kolesterol":
      return nilai < 200 ? Colors.green : Colors.red;

    case "Asam Urat":
      return nilai <= 7 ? Colors.green : Colors.red;

    case "Tekanan Darah":
      return nilai <= 120 ? Colors.green : Colors.red;

    default:
      return Colors.black;
  }
}
