
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Data {
final int id;
final String name;
final String email;
//final String address;

Data({required this.id,required this.name, required this.email});

factory Data.fromJson(Map<String, dynamic> json) {
return Data(
id: json['id'],
name: json['name'],
email: json['email'],
);
}
}