import 'package:flutter/material.dart';
import 'views/homepage.dart';
import 'views/calculadora_simple.dart';
import 'views/calculadora_financiera.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Menú de Calculadoras',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const HomePage(),
      routes: {
        '/simple': (context) => const CalculadoraSimple(),
        '/financiera': (context) => const CalculadoraFinancieraApp(),
      },
    );
  }
}

