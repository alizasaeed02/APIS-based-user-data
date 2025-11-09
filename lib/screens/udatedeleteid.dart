import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:user/screens/usr1.dart';

class UserManagementApp extends StatefulWidget {
  const UserManagementApp({Key? key}) : super(key: key);

  @override
  State<UserManagementApp> createState() => _UserManagementAppState();
}

class _UserManagementAppState extends State<UserManagementApp> {
  late Future<List<Data>> usersFuture;
  TextEditingController idController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController usernameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController idDeleteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    usersFuture = fetchUsers();
  }

  Future<List<Data>> fetchUsers() async {
    final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/users'));
    if (response.statusCode == 200) {
      final List<dynamic> usersData = jsonDecode(response.body);
      final users = usersData.map((user) => Data.fromJson(user)).toList().cast<Data>();
      return users;
    } else {
      throw Exception('Failed to fetch users data');
    }
  }

  Future<void> updateUser(int id) async {
    final updatedName = nameController.text;
    final updatedEmail = emailController.text;

    final updatedUser = Data(
        id: id,
        name: updatedName,
        email: updatedEmail);

    final updatedUserList = await fetchUsers();
    final index = updatedUserList.indexWhere((user) => user.id == id);

    if (index >= 0) {
      updatedUserList[index] = updatedUser;
    }

    final response = await http.put(
      Uri.parse('https://jsonplaceholder.typicode.com/users/$id'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({
        'id': id,
        'name': updatedName,
        'email': updatedEmail,
      }),
    );

    if (response.statusCode == 200) {
      setState(() {
        usersFuture = Future.value(updatedUserList);
        nameController.clear();
        idController.clear();
        usernameController.clear();
        emailController.clear();
        idDeleteController.clear();
      });
    }
  }

  Future<void> deleteUser(int id) async {
    final response = await http.delete(
      Uri.parse('https://jsonplaceholder.typicode.com/users/$id'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );

    if (response.statusCode == 200) {
      print(response.body);
      setState(() {
        usersFuture = fetchUsers().then((users) {
          return users!.where((user) => user.id != id).toList();
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('User Data Update & Delete'),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                FutureBuilder<List<Data>>(
                  future: usersFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const CircularProgressIndicator();
                    } else if (snapshot.hasError) {
                      return Text('Error: ${snapshot.error}');
                    } else if (!snapshot.hasData) {
                      return const Text('No user data available.');
                    } else {
                      final userList = snapshot.data!;

                      return Column(
                        children: [
                          const Text('User Data:'),
                          for (var user in userList)
                            ListTile(
                              title: Text('ID: ${user.id}'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Name: ${user.name}'),
                                  Text('Email: ${user.email}'),
                                ],
                              ),
                            ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: idController,
                            decoration: const InputDecoration(labelText: 'User ID to Update'),
                            keyboardType: TextInputType.number,
                          ),
                          TextField(
                            controller: nameController,
                            decoration: const InputDecoration(labelText: 'Name'),
                          ),
                          TextField(
                            controller: emailController,
                            decoration: const InputDecoration(labelText: 'Email'),
                          ),
                          const SizedBox(height: 16),

                          // New TextFields and Button for deletion
                          TextField(
                            controller: idDeleteController,
                            decoration: const InputDecoration(labelText: 'User ID to Delete'),
                            keyboardType: TextInputType.number,
                          ),
                          ElevatedButton(
                              child: const Text('Update/delete User Data'),
                              onPressed: () {
                                final userId = int.tryParse(idController.text);
                                final userId1 = int.tryParse(idDeleteController.text);
                                if (userId == userId1) {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                          title: Text("Alert"),
                                          content: Text("No result"),
                                          actions: <Widget>[
                                      TextButton(
                                      child: Text("OK"),
                                      onPressed: () {
                                      Navigator.of(context).pop(); // Close the alert dialog
                                      },
                                      )
                                      ],
                                      );
                                    },
                                  );
                                } else if (userId != null || userId1 != null) {
                                  updateUser(userId!);
                                  deleteUser(userId1!);
                                }
                              }
                          ),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),

      ),
    );
  }
}
