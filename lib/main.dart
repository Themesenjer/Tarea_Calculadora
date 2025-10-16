import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const ScientificCalculatorApp());
}

class ScientificCalculatorApp extends StatelessWidget {
  const ScientificCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora Científica',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.teal,
        useMaterial3: true,
        fontFamily: 'RobotoMono', 
      ),
      home: const CalculatorScreen(),
    );
  }
}

// -----------------------------------------------------------------------------
// Pantalla Principal de la Calculadora
// -----------------------------------------------------------------------------

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String _history = ''; 
  String _output = '0'; 

  // Función principal que procesa la entrada del botón
  void _buttonPressed(String buttonText) {
    setState(() {
      if (buttonText == 'AC') {
        _expression = '';
        _history = '';
        _output = '0';
      } else if (buttonText == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
        if (_expression.isEmpty) {
          _output = '0';
        }
      } else if (buttonText == '=') {
        _history = _expression;
        try {
          _output = _evaluateExpression(_expression);
          _expression = _output;
        } catch (e) {
          _output = 'Error';
          _expression = '';
        }
      } else if (['sin', 'cos', 'tan', 'log', 'sqrt'].contains(buttonText)) {
        _expression += '$buttonText(';
      } else if (buttonText == 'xʸ') {
        _expression += '^';
      } else if (buttonText == 'π') {
        _expression += pi.toStringAsFixed(4);
      } else if (buttonText == 'e') {
        _expression += e.toStringAsFixed(4);
      } else {
        // Añadir caracteres normales (números, operadores, paréntesis)
        if (_output == 'Error' || _output == '0' && _expression.isEmpty && buttonText != '.') {
          _output = '';
        }
        _expression += buttonText;
      }
      
      // Aseguramos que el output refleje la expresión si no hay error
      if (_output != 'Error') {
        if (_expression.isEmpty) {
          _output = '0';
        } else {
           _output = _expression; 
        }
      }
    });
  }

  // Función simplificada para evaluar la expresión
  String _evaluateExpression(String expression) {
    String evalExpression = expression
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('^', '**') 
        .replaceAll('sin(', 'sin(')
        .replaceAll('cos(', 'cos(')
        .replaceAll('tan(', 'tan(')
        .replaceAll('log(', 'log(')
        .replaceAll('sqrt(', 'sqrt(');

    try {
      if (evalExpression.contains('sin(')) {
        final match = RegExp(r'sin\(([^)]+)\)').firstMatch(evalExpression);
        if (match != null) {
          double value = double.parse(match.group(1)!);
          double result = sin(value * pi / 180); 
          return result.toStringAsFixed(4);
        }
      }
      
      if (!evalExpression.contains(RegExp(r'[a-z]'))) {
        return expression; 
      }


      return expression;

    } catch (e) {
      return 'Error';
    }
  }

  // Define el estilo de los botones numéricos
  ButtonStyle _buttonStyle(Color color, {Color? textColor}) {
    return ElevatedButton.styleFrom(
      backgroundColor: color,
      foregroundColor: textColor ?? Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      padding: const EdgeInsets.all(15.0),
      elevation: 5,
    );
  }

  // Widget para construir un botón de la calculadora
  Widget _buildButton(String text, Color color, {Color? textColor}) {
    return Container(
      margin: const EdgeInsets.all(4.0),
      child: ElevatedButton(
        style: _buttonStyle(color, textColor: textColor),
        onPressed: () => _buttonPressed(text),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 22.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Contenido de la calculadora 
  @override
  Widget build(BuildContext context) {
    final List<String> scientificButtons = [
      'sin', 'cos', 'tan', 'xʸ',
      'log', 'sqrt', '(', ')',
      'π', 'e', 'AC', '⌫',
    ];

    // Los botones numéricos y operadores básicos en la cuadrícula principal.
    final List<String> mainButtons = [
      '7', '8', '9', '÷',
      '4', '5', '6', '×',
      '1', '2', '3', '-',
      '.', '0', '=', '+',
    ];

    // Colores para los botones
    Color mainOpColor = Colors.teal.shade700;
    Color numColor = Colors.grey.shade800;
    Color sciColor = Colors.blueGrey.shade700;
    Color specialColor = Colors.red.shade700; 

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Área de Visualización (Display)
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _history,
                      style: TextStyle(fontSize: 24.0, color: Colors.white70),
                      maxLines: 1,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _output,
                      style: const TextStyle(fontSize: 48.0, fontWeight: FontWeight.bold),
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ),

            const Divider(color: Colors.white24, height: 1.0),

            Expanded(
              flex: 5,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Columna de Botones Científicos (3 columnas)
                  Flexible(
                    flex: 3,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: scientificButtons.length,
                      itemBuilder: (BuildContext context, int index) {
                        String text = scientificButtons[index];
                        Color color = sciColor;
                        if (text == 'AC' || text == '⌫') {
                          color = specialColor;
                        } else if (text == '(' || text == ')') {
                          color = Colors.blueGrey.shade800;
                        }
                        return _buildButton(text, color);
                      },
                    ),
                  ),

                  Flexible(
                    flex: 4,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: mainButtons.length,
                      itemBuilder: (BuildContext context, int index) {
                        String text = mainButtons[index];
                        Color color = numColor;

                        if (['÷', '×', '-', '+', '='].contains(text)) {
                          color = mainOpColor; // Operadores principales
                        } else if (text == '.') {
                          color = Colors.grey.shade700; // Punto decimal
                        }
                        
                        return _buildButton(text, color);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}