import 'package:flutter/material.dart';
void main() {
  runApp(CalculadoraApp());
}

class CalculadoraApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF3F4F6),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 18),
        ),
      ),
      home: CalculadoraScreen(),
    );
  }
}

class CalculadoraScreen extends StatefulWidget {
  @override
  _CalculadoraScreenState createState() => _CalculadoraScreenState();
}

class _CalculadoraScreenState extends State<CalculadoraScreen> {
  final TextEditingController _num1Controller = TextEditingController();
  final TextEditingController _num2Controller = TextEditingController();

  double? resultado;
  String mensajeError = "";

  double? _parseNumero(String valor) {
    try {
      return double.parse(valor);
    } catch (e) {
      return null;
    }
  }

  void _operar(String operacion) {
    double? num1 = _parseNumero(_num1Controller.text);
    double? num2 = _parseNumero(_num2Controller.text);

    if (num1 == null || num2 == null) {
      setState(() {
        mensajeError = "⚠️ Ingrese números válidos en ambos campos.";
        resultado = null;
      });
      return;
    }

    setState(() {
      mensajeError = "";
      switch (operacion) {
        case 'sumar':
          resultado = num1 + num2;
          break;
        case 'restar':
          resultado = num1 - num2;
          break;
        case 'multiplicar':
          resultado = num1 * num2;
          break;
        case 'dividir':
          if (num2 == 0) {
            mensajeError = "❌ No se puede dividir entre cero.";
            resultado = null;
          } else {
            resultado = num1 / num2;
          }
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "🧮 Calculadora",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        elevation: 5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _num1Controller,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Número 1",
                      prefixIcon: const Icon(Icons.looks_one, color: Colors.indigo),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF7F9FC),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _num2Controller,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Número 2",
                      prefixIcon: const Icon(Icons.looks_two, color: Colors.indigo),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF7F9FC),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Botones
            Wrap(
              spacing: 15,
              runSpacing: 15,
              alignment: WrapAlignment.center,
              children: [
                _buildBotonOperacion("Sumar", Icons.add, Colors.green, 'sumar'),
                _buildBotonOperacion("Restar", Icons.remove, Colors.orange, 'restar'),
                _buildBotonOperacion("Multiplicar", Icons.clear, const Color.fromARGB(255, 33, 243, 177), 'multiplicar'),
                _buildBotonOperacion("Dividir", Icons.horizontal_rule, const Color.fromARGB(255, 39, 44, 176), 'dividir'),
              ],
            ),

            const SizedBox(height: 40),

            // Resultado o error
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: mensajeError.isNotEmpty
                  ? Text(
                      mensajeError,
                      key: const ValueKey('error'),
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    )
                  : resultado != null
                      ? Container(
                          key: const ValueKey('resultado'),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.indigo.shade50,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            "Resultado: ${resultado!.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  // Widget para construir botones con estilo
  Widget _buildBotonOperacion(String texto, IconData icono, Color color, String operacion) {
    return ElevatedButton.icon(
      onPressed: () => _operar(operacion),
      icon: Icon(icono, size: 24),
      label: Text(
        texto,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 5,
      ),
    );
  }
}


