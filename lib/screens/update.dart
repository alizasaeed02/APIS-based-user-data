import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:user/screens/usr1.dart';

class UpdateUserScreen extends StatefulWidget {
  const UpdateUserScreen({Key? key}) : super(key: key);

  @override
  _UpdateUserScreenState createState() => _UpdateUserScreenState();
}

class _UpdateUserScreenState extends State<UpdateUserScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  Future<Data?> _futureUser = Future<Data?>.value(null);

  Future<Data?> fetchUserData() async {
    final response = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/users/1'), // Fetch user with ID 1
    );

    if (response.statusCode == 200) {
      final user = Data.fromJson(jsonDecode(response.body));
      _nameController.text = '';
      _emailController.text = '';
      return user;
    } else {
      throw Exception('Failed to fetch user data.');
    }
  }

  @override
  void initState() {
    super.initState();
    _futureUser = fetchUserData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Update User Data'),
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'New Name'),
            ),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(hintText: 'New Email'),
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                _updateUserData(_nameController.text, _emailController.text);
              },
              child: const Text('Update Data'),
            ),
            SizedBox(height: 30),
            FutureBuilder<Data?>(
              future: _futureUser,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasData) {
                  return Column(
                    children: [
                      Text('Current Name is: ${snapshot.data!.name}'),
                      SizedBox(height: 20),
                      Text('Current Email is: ${snapshot.data!.email}'),
                    ],
                  );
                } else if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                } else {
                  return const Text('Failed to fetch user data.');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateUserData(String name, String email) async {
    final response = await http.put(
      Uri.parse('https://jsonplaceholder.typicode.com/users/1'), // Update user with ID 1
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'name': name,
        'email': email,
      }),
    );

    if (response.statusCode == 200) {
      final user = Data.fromJson(jsonDecode(response.body));
      setState(() {
        _futureUser = Future.value(user);
        // Clear the input fields after a successful update
        _nameController.text = '';
        _emailController.text = '';
      });
    } else {
      throw Exception('Failed to update user data.');
    }
  }
}

void main() {
  runApp(MaterialApp(home: UpdateUserScreen()));
}