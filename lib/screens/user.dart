import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:user/screens/usr1.dart';
class UserDataScreen extends StatefulWidget {
  @override
  _UserDataScreenState createState() => _UserDataScreenState();
}
class _UserDataScreenState extends State<UserDataScreen> {
  List<Data> userDataList = [];
  @override
  void initState() {
    super.initState();
    fetchData();
  }
  Future<void> fetchData() async {
    for (int userId = 1; userId <= 10; userId++) {
      final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/users/$userId'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final user = Data.fromJson(data);

        setState(() {
          userDataList.add(user);
        });
      } else {
        throw Exception('Failed to load data');
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('User Data (10 Users)'),
      ),
      body: ListView.builder(
        itemCount: userDataList.length,
        itemBuilder: (context, index) {
          final user = userDataList[index];
          return ListTile(
            title: Text('ID: ${user.id}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Name: ${user.name}'),
                Text('Email: ${user.email}'),
              ],
            ),
          );
        },
      ),
    );
  }
}

void main() => runApp(MaterialApp(
  home: UserDataScreen(),
));
