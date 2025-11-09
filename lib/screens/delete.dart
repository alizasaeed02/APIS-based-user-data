import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:user/screens/usr1.dart';
import 'package:http/http.dart' as http;

class DeleteUserScreen extends StatefulWidget {
  const DeleteUserScreen({Key? key}) : super(key: key);

  @override
  _DeleteUserScreenState createState() => _DeleteUserScreenState();
}

class _DeleteUserScreenState extends State<DeleteUserScreen> {
  Future<Data> fetchData() async {
    final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/users/1'));
    if (response.statusCode == 200) {
      final decodedData = jsonDecode(response.body);
      print(response.body);

      Data user = Data.fromJson(decodedData);
      return user;
    } else {
      throw Exception('Failed to fetch data');
    }
  }

  Future<Data> deleteData(String id) async {
    final response = await http.delete(
      Uri.parse('https://jsonplaceholder.typicode.com/users/1'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );

    if (response.statusCode == 200) {
      print(response.body);
      return Data.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to delete data');
    }
  }

  late Future<Data> _fetchUserData;

  @override
  void initState() {
    super.initState();
    _fetchUserData = fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: FutureBuilder(
          future: _fetchUserData,
          builder: (BuildContext context, AsyncSnapshot<Data> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Text('${snapshot.error}');
            } else {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Name is: ${snapshot.data!.name}', style: TextStyle(fontSize: 22)),
                    SizedBox(height: 10),
                    Text('Username is: ${snapshot.data!.email}', style: TextStyle(fontSize: 22)),
                    SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _fetchUserData = deleteData(snapshot.data!.id.toString());
                        });
                      },
                      child: Text('Delete Data'),
                    )
                  ],
                ),
              );
            }
          },
        ),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(home: DeleteUserScreen()));
}
