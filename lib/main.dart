import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de Aforo – Ferry Isla Mujeres',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.blue[700], // azul predominante
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blue[900],
          foregroundColor: Colors.white,
          titleTextStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.yellow[700], // botones amarillos
            foregroundColor: Colors.blue[900],
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: const OutlineInputBorder(),
          labelStyle: TextStyle(color: Colors.blue[900]),
        ),
        cardColor: Colors.white,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
        ),
      ),
      home: const AforoHomePage(),
    );
  }
}

class AforoHomePage extends StatefulWidget {
  const AforoHomePage({super.key});

  @override
  State<AforoHomePage> createState() => _AforoHomePageState();
}

class _AforoHomePageState extends State<AforoHomePage> {
  final TextEditingController _capController = TextEditingController(text: '100');
  final FocusNode _capFocus = FocusNode();

  int _capacidad = 100;
  int _aforo = 0;
  final List<String> _historial = [];
  bool _capApplied = false;

  @override
  void dispose() {
    _capController.dispose();
    _capFocus.dispose();
    super.dispose();
  }

  double get _porcentaje {
    if (_capacidad <= 0) return 0.0;
    return (_aforo / _capacidad).clamp(0.0, 1.0);
  }

  void _applyCapacity() {
    final text = _capController.text.trim();
    final parsed = int.tryParse(text);
    if (parsed == null || parsed <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingrese una capacidad válida (número > 0)')),
      );
      return;
    }

    setState(() {
      _capacidad = parsed;
      _capApplied = true; // bloquear campo y boton aplicar
      if (_aforo > _capacidad) {
        _aforo = _capacidad;
        _historial.insert(0, 'Capacidad establecida a $_capacidad → Aforo ajustado a $_aforo/$_capacidad');
      } else {
        _historial.insert(0, 'Capacidad establecida a $_capacidad');
      }
    });

    _capFocus.unfocus();
  }

  void _changeAforo(int delta) {
    if (delta == 0) return;

    if (delta > 0 && _capacidad <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Establezca una capacidad válida antes de ingresar personas.')),
      );
      return;
    }

    final allowedIncrease = delta > 0 ? (_capacidad - _aforo) : _aforo;
    final actualChange = delta > 0 ? (delta.clamp(0, allowedIncrease)) : (-((-delta).clamp(0, allowedIncrease)));

    if (actualChange == 0) {
      if (delta > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Capacidad alcanzada. No se puede aumentar más.')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aforo ya en cero. No se puede disminuir más.')),
        );
      }
      return;
    }

    setState(() {
      _aforo += actualChange;
  final accion = actualChange > 0 ? 'Entraron +$actualChange' : 'Salieron ${actualChange.abs()}';
  _historial.insert(0, '$accion → Aforo: $_aforo/$_capacidad');
    });
  }

  void _reiniciar() {
    setState(() {
      _aforo = 0;
      _historial.insert(0, 'Reiniciado → Aforo: $_aforo/$_capacidad');
      _capApplied = false; // permitir volver a editar capacidad
    });
  }



  @override
  Widget build(BuildContext context) {
    final pctDisplay = (_porcentaje * 100).toStringAsFixed(0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Aforo – Ferry Isla Mujeres'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Imagen ilustrativa
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                'https://imgs.search.brave.com/mlsSkl65fiScx8zs6xAz7y9aKBQmwmCSTpN4RF_LCLs/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly9tZWRp/YS5pc3RvY2twaG90/by5jb20vaWQvOTUx/OTc4NzMwL3Bob3Rv/L2lzbGEtbXVqZXJl/cy1pc2xhbmQtc2Vh/LXBsdXMtcGVvcGxl/LXNpdHRpbmctZG93/bi1pbnNpZGUtdWx0/cmFtYXItZmVycnkt/dmlldy1pbi1xdWlu/dGFuYS1yb28uanBn/P3M9NjEyeDYxMiZ3/PTAmaz0yMCZjPTJs/a3N6eEVpQjF5NEVO/NGVIU2NPdGs1Q1Nv/aVM4TTBXZ3hGVXYz/bUlISTQ9?auto=format&fit=crop&w=1200&q=60',
                height: 160,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 12),

            // Campo de capacidad + boton aplicar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _capController,
                    focusNode: _capFocus,
                    keyboardType: TextInputType.number,
                    enabled: !_capApplied,
                    decoration: const InputDecoration(
                      labelText: 'Capacidad máxima',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _capApplied ? null : _applyCapacity,
                  child: const Text('Aplicar'),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Panel de estado
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // Left: info y barra
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Aforo: $_aforo / $_capacidad', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.blue[900])),
                          const SizedBox(height: 8),
                          Text('$pctDisplay% ocupado', style: TextStyle(color: Colors.blue[900])),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: _capacidad > 0 ? _porcentaje : 0),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Right: semaforo
                    Container(
                      width: 56,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          // Green
                          _lightCircle(_porcentaje * 100 < 60 ? Colors.green : Colors.grey[400]!),
                          // Yellow
                          _lightCircle((_porcentaje * 100 >= 60 && _porcentaje * 100 <= 89) ? Colors.yellow[700]! : Colors.grey[400]!),
                          // Red
                          _lightCircle(_porcentaje * 100 >= 90 ? Colors.red : Colors.grey[400]!),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Botonera de control
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                // calcular habilitación para cada botón según capacidad y aforo
                _controlButton('+1', () => _changeAforo(1), enabled: (_aforo + 1) <= _capacidad),
                _controlButton('+2', () => _changeAforo(2), enabled: (_aforo + 2) <= _capacidad),
                _controlButton('+5', () => _changeAforo(5), enabled: (_aforo + 5) <= _capacidad),
                _controlButton('-1', () => _changeAforo(-1), enabled: (_aforo - 1) >= 0),
                _controlButton('-2', () => _changeAforo(-2), enabled: (_aforo - 2) >= 0),
                _controlButton('-5', () => _changeAforo(-5), enabled: (_aforo - 5) >= 0),
                ElevatedButton.icon(
                  onPressed: _reiniciar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reiniciar'),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Historial de eventos
            const Text('Historial de eventos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Expanded(
              child: _historial.isEmpty
                  ? Center(child: Text('No hay eventos aún', style: TextStyle(color: Colors.grey[600])))
                  : ListView.builder(
                      itemCount: _historial.length,
                      itemBuilder: (context, index) {
                        final text = _historial[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              color: Colors.blueGrey[50],
                              padding: const EdgeInsets.all(12),
                              child: Text(text, style: TextStyle(color: Colors.blue[900])),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _controlButton(String label, VoidCallback onPressed, {bool enabled = true}) {
    return ElevatedButton(
      onPressed: enabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: enabled ? Colors.yellow[700] : Colors.grey[400],
        foregroundColor: enabled ? Colors.blue[900] : Colors.grey[700],
      ),
      child: Text(label),
    );
  }

  Widget _lightCircle(Color color) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
