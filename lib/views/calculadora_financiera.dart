import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' show exp, log;

void main() {
  runApp(const CalculadoraFinancieraApp());
}

class CalculadoraFinancieraApp extends StatelessWidget {
  const CalculadoraFinancieraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora Financiera',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF3F4F6),
      ),
      home: const CalculadoraFinancieraScreen(),
    );
  }
}

class CalculadoraFinancieraScreen extends StatefulWidget {
  const CalculadoraFinancieraScreen({super.key});

  @override
  State<CalculadoraFinancieraScreen> createState() => _CalculadoraFinancieraScreenState();
}

class _CalculadoraFinancieraScreenState extends State<CalculadoraFinancieraScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _montoController = TextEditingController();
  final TextEditingController _tasaController = TextEditingController();
  final TextEditingController _plazoController = TextEditingController();

  double? _pagoMensual; // resultado (null = no mostrar)
  String _mensajeError = "";

  // Para animación ligera al mostrar resultado
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _scaleAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOutBack);
  }

  @override
  void dispose() {
    _montoController.dispose();
    _tasaController.dispose();
    _plazoController.dispose();
    _animController.dispose();
    super.dispose();
  }

  // convierte texto a double de forma segura
  double? _toDouble(String s) {
    if (s.trim().isEmpty) return null;
    return double.tryParse(s.replaceAll(',', '.').trim());
  }

  // Limpia teclado y quita focus
  void _unfocus() => FocusScope.of(context).unfocus();

  // Lógica para calcular pago mensual con la fórmula de amortización
  void _calcularPagoMensual() {
    _unfocus();

    // Reset mensaje
    setState(() {
      _mensajeError = "";
      _pagoMensual = null;
    });

    // validaciones del formulario (TextFormFields tienen validators)
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final double? monto = _toDouble(_montoController.text);
    final double? tasaAnual = _toDouble(_tasaController.text);
    final double? plazoAnios = _toDouble(_plazoController.text);

    if (monto == null || tasaAnual == null || plazoAnios == null) {
      setState(() {
        _mensajeError = "Ingrese valores numéricos válidos en todos los campos.";
      });
      return;
    }

    if (monto <= 0) {
      setState(() {
        _mensajeError = "El monto del préstamo debe ser mayor que 0.";
      });
      return;
    }

    if (plazoAnios <= 0) {
      setState(() {
        _mensajeError = "El plazo debe ser mayor que 0 años.";
      });
      return;
    }

    // número de pagos
    final int n = (plazoAnios * 12).round();

    // tasa mensual en decimal
    final double r = (tasaAnual / 100) / 12;

    double pago;

    if (r == 0) {
      // Caso sin interés: pago = monto / n
      pago = monto / n;
    } else {
      // Fórmula: P * [ r(1+r)^n ] / [ (1+r)^n - 1 ]
      final double powFactor = (1 + r).pow(n);
      pago = monto * (r * powFactor) / (powFactor - 1);
    }

    setState(() {
      _pagoMensual = pago;
      _mensajeError = "";
    });

    // iniciar animación
    _animController.reset();
    _animController.forward();
  }

  // pequeño helper para formatear numeros a 2 decimales con coma o punto según preferencia simple
  String _formatCurrency(double value) {
    // No usamos paquete intl para mantener simple; formateamos con 2 decimales.
    return '\$' + value.toStringAsFixed(2);
  }

  // Botón limpiar
  void _limpiar() {
    _montoController.clear();
    _tasaController.clear();
    _plazoController.clear();
    setState(() {
      _pagoMensual = null;
      _mensajeError = "";
    });
  }

  @override
  Widget build(BuildContext context) {
    // InputFormatter para permitir solo números y punto/coma
    final List<TextInputFormatter> numberInputFormatters = [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora Financiera'),
        centerTitle: true,
        elevation: 4,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            children: [
              // Tarjeta principal
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 6))],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Datos del préstamo',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Monto del préstamo
                      TextFormField(
                        controller: _montoController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: numberInputFormatters,
                        decoration: InputDecoration(
                          labelText: 'Monto del préstamo',
                          prefixIcon: const Icon(Icons.attach_money),
                          hintText: 'Ej. 10000',
                          filled: true,
                          fillColor: const Color(0xFFF7F9FC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (value) {
                          final v = _toDouble(value ?? '');
                          if (v == null) return 'Ingrese un monto válido';
                          if (v <= 0) return 'El monto debe ser mayor que 0';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Tasa anual %
                      TextFormField(
                        controller: _tasaController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: numberInputFormatters,
                        decoration: InputDecoration(
                          labelText: 'Tasa de interés anual (%)',
                          prefixIcon: const Icon(Icons.percent),
                          hintText: 'Ej. 7.5',
                          filled: true,
                          fillColor: const Color(0xFFF7F9FC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (value) {
                          final v = _toDouble(value ?? '');
                          if (v == null) return 'Ingrese una tasa válida';
                          if (v < 0) return 'La tasa no puede ser negativa';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Plazo en años
                      TextFormField(
                        controller: _plazoController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: numberInputFormatters,
                        decoration: InputDecoration(
                          labelText: 'Plazo (años)',
                          prefixIcon: const Icon(Icons.calendar_month),
                          hintText: 'Ej. 5',
                          filled: true,
                          fillColor: const Color(0xFFF7F9FC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (value) {
                          final v = _toDouble(value ?? '');
                          if (v == null) return 'Ingrese un plazo válido';
                          if (v <= 0) return 'El plazo debe ser mayor que 0';
                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      // Botones
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _calcularPagoMensual,
                              icon: const Icon(Icons.calculate),
                              label: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Text('Calcular pago mensual', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              ),
                              style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed: _limpiar,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                              child: Icon(Icons.refresh),
                            ),
                            style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 26),

              // Mensaje de error
              if (_mensajeError.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.redAccent),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_mensajeError, style: const TextStyle(color: Colors.redAccent))),
                    ],
                  ),
                ),

              // Resultado con animación
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: _pagoMensual == null
                    ? const SizedBox.shrink(key: ValueKey('empty'))
                    : ScaleTransition(
                        key: const ValueKey('resultado'),
                        scale: _scaleAnim,
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.indigo.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Pago mensual estimado', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              Text(
                                _formatCurrency(_pagoMensual!),
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.indigo),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Basado en monto, tasa anual y plazo ingresados.',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),

              const SizedBox(height: 16),
              // Pequeña ayuda / notas
              Text(
                'Notas: la fórmula asume pagos mensuales fijos. Para tasas 0% el pago se divide equitativamente.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// extensión para pow con double y entero (sin importar dart:math import explícito)
extension _DoublePow on double {
  double pow(int exponent) {
    // Usamos pow sencillo: (1 + r)^n requiere pow de double, pero evitar importar dart:math repetido.
    // Implementamos con exp/log para evitar dependencia visual; para n pequeño funciona bien.
    return double.parse(mathPow(this, exponent).toString());
  }
}

// Helper math pow usando dart:math (implementación local para evitar confusión)
num mathPow(num base, num exponent) {
  // Si el exponente es entero >=0, usar multiplicación rápida
  if (exponent is int && exponent >= 0) {
    double result = 1;
    for (int i = 0; i < exponent; i++) {
      result *= base.toDouble();
    }
    return result;
  }
  // Fallback general: usar exp & ln para no depender de import directo
  return base.toDouble().powGeneral(exponent.toDouble());
}

extension _PowGeneral on double {
  double powGeneral(double exponent) {
    return double.parse((exp(exponent * log(this))).toString());
  }
}

// Funciones exp y log sin dependencia directa: importamos desde dart:math aquí


