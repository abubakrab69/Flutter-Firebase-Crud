import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase/home_screen.dart';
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
    userData.clear();
    final data = await dbRef.get();
    setState(() {
      for (var doc in data.docs) {
        userData.add(doc.data());
      }
    });
  }

  @override
  void initState() {
    super.initState();

    dbRef.snapshots().listen((snapshot) {
      userData.clear();

      for (var doc in snapshot.docs) {
        userData.add({...doc.data(), 'id': doc.id});
      }

      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Firebase Crud', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.cyan,
      ),
      body: ListView(
        children: [
          for (var user in userData)
            ListTile(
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
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.cyan,
        onPressed: () {
          Get.to(() => HomeScreen());
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
