import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit Conversion System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: _isDarkMode ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: _isDarkMode ? Colors.black : Colors.white,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.yellow,
          foregroundColor: Colors.black,
        ),
        drawerTheme: DrawerThemeData(
          backgroundColor: Colors.yellow[400],
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.pressed)) return Colors.grey;
              return Colors.yellow;
            }),
            foregroundColor: MaterialStateProperty.all(Colors.black),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.yellow, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.yellow, width: 2),
          ),
          labelStyle: const TextStyle(color: Colors.yellow),
        ),
      ),
      home: ConverterHome(
        toggleTheme: () {
          setState(() {
            _isDarkMode = !_isDarkMode;
          });
        },
      ),
    );
  }
}

class ConverterHome extends StatefulWidget {
  final VoidCallback toggleTheme;
  const ConverterHome({super.key, required this.toggleTheme});

  @override
  State<ConverterHome> createState() => _ConverterHomeState();
}

class _ConverterHomeState extends State<ConverterHome> {
  int _selectedPageIndex = 0;

  final TextEditingController _cmInController = TextEditingController();
  String _cmInResult = "";
  final List<String> _cmInHistory = [];

  final TextEditingController _speedController = TextEditingController();
  String _speedResult = "";
  final List<String> _speedHistory = [];

  void convertCmToInches() {
    double? cm = double.tryParse(_cmInController.text);
    if (cm == null) {
      setState(() => _cmInResult = "Enter a valid number");
      return;
    }
    double inches = cm / 2.54;
    setState(() {
      _cmInResult = "${inches.toStringAsFixed(2)} in";
      _cmInHistory.insert(0, "${cm.toStringAsFixed(2)} cm → $_cmInResult");
      if (_cmInHistory.length > 5) _cmInHistory.removeLast();
    });
  }

  void convertInchesToCm() {
    double? inches = double.tryParse(_cmInController.text);
    if (inches == null) {
      setState(() => _cmInResult = "Enter a valid number");
      return;
    }
    double cm = inches * 2.54;
    setState(() {
      _cmInResult = "${cm.toStringAsFixed(2)} cm";
      _cmInHistory.insert(0, "${inches.toStringAsFixed(2)} in → $_cmInResult");
      if (_cmInHistory.length > 5) _cmInHistory.removeLast();
    });
  }

  void convertKmToMph() {
    double? kmh = double.tryParse(_speedController.text);
    if (kmh == null) {
      setState(() => _speedResult = "Enter a valid number");
      return;
    }
    double mph = kmh * 0.621371;
    setState(() {
      _speedResult = "${mph.toStringAsFixed(2)} mph";
      _speedHistory.insert(0, "${kmh.toStringAsFixed(2)} km/h → $_speedResult");
      if (_speedHistory.length > 5) _speedHistory.removeLast();
    });
  }

  void convertMphToKmh() {
    double? mph = double.tryParse(_speedController.text);
    if (mph == null) {
      setState(() => _speedResult = "Enter a valid number");
      return;
    }
    double kmh = mph / 0.621371;
    setState(() {
      _speedResult = "${kmh.toStringAsFixed(2)} km/h";
      _speedHistory.insert(0, "${mph.toStringAsFixed(2)} mph → $_speedResult");
      if (_speedHistory.length > 5) _speedHistory.removeLast();
    });
  }

  void clearCurrentConverter() {
    if (_selectedPageIndex == 0) {
      setState(() {
        _cmInController.clear();
        _cmInResult = "";
      });
    } else {
      setState(() {
        _speedController.clear();
        _speedResult = "";
      });
    }
  }

  void copyResult() {
    if (_selectedPageIndex == 0 && _cmInResult.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _cmInResult));
    } else if (_selectedPageIndex == 1 && _speedResult.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _speedResult));
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
  }

  Widget _getPageContent() {
    if (_selectedPageIndex == 0) {
      return _buildConverter(
        controller: _cmInController,
        label: "Enter value in CM or IN",
        result: _cmInResult,
        history: _cmInHistory,
        buttons: [
          ["CM → IN", convertCmToInches],
          ["IN → CM", convertInchesToCm],
        ],
      );
    } else {
      return _buildConverter(
        controller: _speedController,
        label: "Enter value in KM/H or MPH",
        result: _speedResult,
        history: _speedHistory,
        buttons: [
          ["KM/H → MPH", convertKmToMph],
          ["MPH → KM/H", convertMphToKmh],
        ],
      );
    }
  }

  Widget _buildConverter({
    required TextEditingController controller,
    required String label,
    required String result,
    required List<String> history,
    required List<List<dynamic>> buttons,
  }) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDark ? Colors.white : Colors.black;
    Color fieldBackground = isDark ? Colors.grey[900]! : Colors.white;

    return SingleChildScrollView(
      child: Column(
        children: [
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: TextStyle(color: textColor),
            cursorColor: Colors.yellow,
            onSubmitted: (_) => buttons[0][1](),
            decoration: InputDecoration(
              labelText: label,
              filled: true,
              fillColor: fieldBackground,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: buttons
                .map((b) => ElevatedButton(
                      onPressed: b[1],
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow,
                        foregroundColor: Colors.black,
                      ),
                      child: Text(b[0]),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: clearCurrentConverter,
                icon: const Icon(Icons.clear),
                label: const Text("Clear"),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red, foregroundColor: Colors.white),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: copyResult,
                icon: const Icon(Icons.copy),
                label: const Text("Copy"),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue, foregroundColor: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            result,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          if (history.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text("History:", style: TextStyle(color: Colors.yellow, fontSize: 18)),
            ...history.map(
              (h) => Text(
                h,
                style: TextStyle(color: textColor),
              ),
            ),
          ]
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          _selectedPageIndex == 0 ? "CM / IN Converter" : "KM/H ↔ MPH Converter",
        ),
        actions: [
          IconButton(
            onPressed: widget.toggleTheme,
            icon: const Icon(Icons.brightness_6),
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            const DrawerHeader(
              child: Icon(Icons.settings, size: 50, color: Colors.black),
            ),
            ListTile(
              leading: const Icon(Icons.straighten, color: Colors.black),
              title: const Text("CM / IN Converter", style: TextStyle(color: Colors.black)),
              onTap: () {
                setState(() => _selectedPageIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.speed, color: Colors.black),
              title: const Text("KM/H ↔ MPH Converter", style: TextStyle(color: Colors.black)),
              onTap: () {
                setState(() => _selectedPageIndex = 1);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _getPageContent(),
      ),
    );
  }
}
