import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'admin_screen.dart';

class KelolaUserScreen extends StatelessWidget {
  const KelolaUserScreen({super.key});

  Future<void> ubahRole(String docId, String role) async {
    await FirebaseFirestore.instance.collection('users').doc(docId).update({
      'role': role,
    });
  }

  Future<void> hapusUser(String docId) async {
    await FirebaseFirestore.instance.collection('users').doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7F9),

      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text(
          "Kelola Pengguna",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var user = snapshot.data!.docs[index];

              String role = user['role'] ?? 'user';

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),

                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.green.shade100,
                    child: const Icon(Icons.person),
                  ),

                  title: Text(user['nama'] ?? '-'),

                  subtitle: Text(user['email'] ?? '-'),

                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: role == "admin" ? Colors.orange : Colors.green,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      role,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.admin_panel_settings,
                        color: Colors.orange,
                      ),
                      title: const Text("Jadikan Admin"),
                      onTap: () async {
                        await ubahRole(user.id, "admin");

                        Navigator.pop(context);
                      },
                    ),

                    ListTile(
                      leading: const Icon(Icons.person, color: Colors.green),
                      title: const Text("Jadikan User"),
                      onTap: () async {
                        await ubahRole(user.id, "user");

                        Navigator.pop(context);
                      },
                    ),

                    ListTile(
                      leading: const Icon(Icons.delete, color: Colors.red),
                      title: const Text("Hapus User"),
                      onTap: () async {
                        bool? hapus = await showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text("Konfirmasi"),
                              content: const Text(
                                "Yakin ingin menghapus user ini?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context, false);
                                  },
                                  child: const Text("Batal"),
                                ),

                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context, true);
                                  },
                                  child: const Text("Hapus"),
                                ),
                              ],
                            );
                          },
                        );

                        if (hapus == true) {
                          await hapusUser(user.id);
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
