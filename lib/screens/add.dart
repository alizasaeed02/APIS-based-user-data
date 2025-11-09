import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:user/screens/usr1.dart';
Future<Data> addUserData(String name, String email) async {
  final response = await http.post(
    Uri.parse('https://jsonplaceholder.typicode.com/users'),
    headers: <String, String>{
      'Content-Type':'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'name': name,
      'email': email,
    }),
  );
  if (response.statusCode == 201) {
    print(response.body);
    Data userModel = Data.fromJson(jsonDecode(response.body));
    return userModel;
  } else {
    throw Exception('Failed to add data.');
  }
}

class add extends StatefulWidget {
  const add({Key? key}) : super(key: key);

  @override
  State<add> createState() => _addState();
}

class _addState extends State<add> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  Future<Data>? _futureUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8),
        child: (_futureUser == null) ? buildColumn() : buildFutureBuilder(),
      ),
    );
  }

  Column buildColumn() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(hintText: 'Enter name'),
        ),
        TextField(
          controller: _emailController,
          decoration: const InputDecoration(hintText: 'Enter email'),
        ),
        SizedBox(height: 10),
        ElevatedButton(
          onPressed: () {
            setState(() {
              _futureUser = addUserData(_nameController.text, _emailController.text);
            });
          },
          child: const Text('Add Data'),
        ),
      ],
    );
  }

  Widget buildFutureBuilder() {
    return FutureBuilder<Data>(
      future: _futureUser,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        } else if (snapshot.hasData) {
          return Column(
            children: [
              Column(
                children: [
                  Text('Name is: ${snapshot.data!.name}'),
                  SizedBox(height: 20),
                  Text('Email is: ${snapshot.data!.email}'),
                ],
              ),
            ],
          );
        } else if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        } else {
          return const Text('Press the button to add data');
        }
      },
    );
  }
}
