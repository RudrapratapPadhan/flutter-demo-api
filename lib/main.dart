import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

Future<List<Results>> fetchApi() async {
  final response = await http.get(
    Uri.parse('https://rickandmortyapi.com/api/character'),
  );

  if (response.statusCode == 200) {
    final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
    final resultList = jsonData['results'] as List<dynamic>;

    return resultList
        .map((json) => Results.fromJson(json as Map<String, dynamic>))
        .toList();
  } else {
    throw Exception('Failed load to data');
  }
} //this method contains response or data

class Origin {
  final String name;
  final String url;

  Origin({required this.name, required this.url});

  factory Origin.fromJson(Map<String, dynamic> json) {
    return Origin(name: json['name'] ?? '', url: json['url'] ?? '');
  }
}

class Location {
  final String name;
  final String url;
  Location({required this.name, required this.url});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(name: json['name'] ?? '', url: json['url'] ?? '');
  }
}

class Results {
  final int id;
  final String name;
  final String status;
  final String species;
  String? type;
  final String gender;
  final String image;
  final Origin origin;
  final Location location;

  Results({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    this.type,
    required this.gender,
    required this.image,
    required this.origin,
    required this.location,
  });

  factory Results.fromJson(Map<String, dynamic> data) {
    return Results(
      id: data['id'] as int,
      name: data['name'] as String,
      status: data['status'] as String,
      species: data['species'] as String,
      type: data['type'] as String?,
      gender: data['gender'] as String,
      image: data['image'] as String,
      origin: Origin.fromJson(data['origin'] as Map<String, dynamic>),
      location: Location.fromJson(data['location'] as Map<String, dynamic>),
    );
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Future<List<Results>> futureResults;

  @override
  void initState() {
    super.initState();
    futureResults = fetchApi();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Rick and Morty API',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),

      home: Scaffold(
        appBar: AppBar(title: const Text("Fetching some random data")),
        body: SafeArea(
          child: FutureBuilder(
            future: futureResults,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final character = snapshot.data![index];
                    return Card(
                      margin: EdgeInsets.all(8),
                      child: ListTile(
                        leading: Image.network(character.image,height: 50,width: 50,fit: BoxFit.cover,),
                        title: Text(
                          character.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                        subtitle: Text('${character.status} - ${character.species}'),
                      ),
                    );
                  },
                );
              } else if (snapshot.hasError) {
                  return Center(child: Text('${snapshot.error}'));
              }
              return const CircularProgressIndicator(color: Colors.redAccent,);
            },
          ),
        ),
      ),
    );
  }
}
