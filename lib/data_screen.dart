import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase/home_screen.dart';
import 'package:flutter_firebase/update_user_screen.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/state_manager.dart';

class DataScreen extends StatefulWidget {
  const DataScreen({super.key});

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  final dbRef = FirebaseFirestore.instance.collection('users');

  List<Map<String, dynamic>> userData = [];

  void fetchData() async {
    // final data = await dbRef.get();
    dbRef.snapshots().listen((data) {
      userData.clear();
      setState(() {
        for (var doc in data.docs) {
          userData.add(doc.data());
        }
      });
    });
  }

  @override
  void initState() {
    fetchData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Firebase Crud', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.cyan,
      ),
      body: StreamBuilder(
        stream: dbRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.data != null) {
            return ListView(
              children: [
                for (var user in userData)
                  ListTile(
                    onTap: () {
                      Get.to(() => UpdateUserScreen(users: user));
                    },
                    leading: CircleAvatar(
                      child: Icon(Icons.person, size: 30, color: Colors.black),
                      backgroundColor: Colors.grey.shade300,
                      radius: 27,
                    ),
                    title: Text(user['name']),
                    subtitle: Text(user['email']),
                    trailing: IconButton(
                      onPressed: () {
                        dbRef.doc(user['id']).delete();
                      },
                      icon: Icon(Icons.delete, color: Colors.red),
                    ),
                  ),
              ],
            );
          }
          return Center(child: Text('Data not found'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.cyan,
        onPressed: () {
          Get.to(() => HomeScreen());
        },
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
