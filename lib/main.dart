import 'package:flutter/material.dart';
import 'package:user/screens/delete.dart';
import 'package:user/screens/udatedeleteid.dart';
import 'package:user/screens/update.dart';
import 'package:user/screens/user.dart';
import 'package:user/screens/usr1.dart';
import 'package:user/screens/add.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home:UserManagementApp(),
    );
  }
}
