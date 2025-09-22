import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CW1 Flutter App',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _themeMode,
      home: HomeScreen(onToggleTheme: _toggleTheme),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  HomeScreen({required this.onToggleTheme});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _counter = 0;
  bool _showFirstImage = true;
  late AnimationController _controller;
  late Animation<double> _animation;
  late SharedPreferences _prefs;

  final String _counterKey = 'counter';
  final String _imageKey = 'image';

  @override
  void initState() {
    super.initState();
    _initSharedPrefs();

    _controller = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  Future<void> _initSharedPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      _counter = _prefs.getInt(_counterKey) ?? 0;
      _showFirstImage = _prefs.getBool(_imageKey) ?? true;
    });
  }

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
    _prefs.setInt(_counterKey, _counter);
  }

  void _toggleImage() {
    _controller.reset();
    setState(() {
      _showFirstImage = !_showFirstImage;
    });
    _prefs.setBool(_imageKey, _showFirstImage);
    _controller.forward();
  }

  void _resetApp() async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Reset'),
        content: Text('Are you sure you want to reset all data?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text('Reset')),
        ],
      ),
    );

    if (confirm) {
      setState(() {
        _counter = 0;
        _showFirstImage = true;
      });
      await _prefs.remove(_counterKey);
      await _prefs.remove(_imageKey);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildImageWidget() {
    return FadeTransition(
      opacity: _animation,
      child: Image.asset(
        _showFirstImage ? 'assets/image1.jpg' : 'assets/image2.jpg',
        height: 200,
        key: ValueKey<bool>(_showFirstImage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('CW1 Flutter App')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Counter: $_counter', style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: 20),
              ElevatedButton(onPressed: _incrementCounter, child: Text('Increment')),
              SizedBox(height: 30),
              AnimatedBuilder(
                animation: _controller,
                builder: (_, child) => _buildImageWidget(),
              ),
              SizedBox(height: 20),
              ElevatedButton(onPressed: _toggleImage, child: Text('Toggle Image')),
              SizedBox(height: 20),
              ElevatedButton(onPressed: widget.onToggleTheme, child: Text('Toggle Theme')),
              SizedBox(height: 20),
              OutlinedButton(
                onPressed: _resetApp,
                child: Text('Reset'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: BorderSide(color: Colors.red),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}