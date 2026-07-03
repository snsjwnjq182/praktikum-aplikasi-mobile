import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tugas Stream & Future',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const MainHomePage(),
    );
  }
}

// ==========================================
// MAIN HOME PAGE (NAVIGASI TAB)
// ==========================================
class MainHomePage extends StatelessWidget {
  const MainHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tugas Modifikasi Flutter'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.download), text: 'Proyek 1: Loading'),
              Tab(icon: Icon(Icons.timer), text: 'Proyek 2: Stopwatch'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            DataFetchingPage(), // Tampilan Proyek 1
            StopWatchPage(),    // Tampilan Proyek 2
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PROYEK 1: APLIKASI PENGAMBILAN DATA (LOADING BAR + BATAL)
// ==========================================
class DataFetchingPage extends StatefulWidget {
  const DataFetchingPage({super.key});

  @override
  State<DataFetchingPage> createState() => _DataFetchingPageState();
}

class _DataFetchingPageState extends State<DataFetchingPage> {
  bool _isLoading = false;
  bool _isCancelled = false;
  double _progress = 0.0;
  String _statusText = "Belum ada data";

  void _startFetching() async {
    setState(() {
      _isLoading = true;
      _isCancelled = false;
      _progress = 0.0;
      _statusText = "Mengambil data...";
    });

    // Simulasi loading selama 3 detik (dipecah per 100ms agar progress bar bergerak mulus)
    int totalSteps = 30; 
    for (int i = 1; i <= totalSteps; i++) {
      await Future.delayed(const Duration(milliseconds: 100));
      
      // Jika tombol batal ditekan, hentikan perulangan (proses Future)
      if (_isCancelled) return; 

      setState(() {
        _progress = i / totalSteps;
      });
    }

    setState(() {
      _isLoading = false;
      _statusText = "Data berhasil diambil!";
    });
  }

  void _cancelFetching() {
    setState(() {
      _isCancelled = true;
      _isLoading = false;
      _progress = 0.0;
      _statusText = "Proses dibatalkan";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _statusText,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          if (_isLoading) ...[
            LinearProgressIndicator(value: _progress),
            const SizedBox(height: 10),
            Text("${(_progress * 100).toInt()}%"),
          ],
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: _isLoading ? null : _startFetching,
                child: const Text("Mulai Ambil Data"),
              ),
              ElevatedButton(
                onPressed: _isLoading ? _cancelFetching : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Batal"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==========================================
// PROYEK 2: APLIKASI DOUBLE DIGITAL STOPWATCH
// ==========================================
class StopWatchPage extends StatelessWidget {
  const StopWatchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: const [
          SizedBox(height: 20),
          // Membuat dua buah stopwatch mandiri secara bersamaan
          SingleStopWatchWidget(stopwatchName: "Stopwatch 1"),
          Divider(height: 40, thickness: 2),
          SingleStopWatchWidget(stopwatchName: "Stopwatch 2"),
        ],
      ),
    );
  }
}

// Komponen Reusable untuk satu Stopwatch utuh
class SingleStopWatchWidget extends StatefulWidget {
  final String stopwatchName;
  const SingleStopWatchWidget({super.key, required this.stopwatchName});

  @override
  State<SingleStopWatchWidget> createState() => _SingleStopWatchWidgetState();
}

class _SingleStopWatchWidgetState extends State<SingleStopWatchWidget> {
  late StreamController<int> _streamController;
  int _counter = 0;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _streamController = StreamController<int>.broadcast();
  }

  // Logika perubahan warna angka berdasarkan nilai detik
  Color _getCounterColor(int value) {
    if (value < 10) {
      return Colors.green;
    } else if (value <= 20) {
      return Colors.orange; // Menggunakan orange/yellow agar lebih kontras di layar putih
    } else {
      return Colors.red;
    }
  }

  void _start() {
    if (_isRunning) return;

    setState(() {
      _isRunning = true;
    });

    Future.doWhile(() async {
      if (!_isRunning) return false;

      await Future.delayed(const Duration(seconds: 1));

      if (_streamController.isClosed || !_isRunning) return false;

      _counter++;
      _streamController.add(_counter);

      return true;
    });
  }

  void _stop() {
    setState(() {
      _isRunning = false;
    });
  }

  void _reset() {
    _stop();
    setState(() {
      _counter = 0;
    });
    if (!_streamController.isClosed) {
      _streamController.add(_counter);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          Text(
            widget.stopwatchName,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          StreamBuilder<int>(
            stream: _streamController.stream,
            initialData: 0,
            builder: (context, snapshot) {
              int currentValue = snapshot.data ?? 0;

              return Text(
                '$currentValue detik',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: _getCounterColor(currentValue), // Mengubah warna dinamis
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: _isRunning ? null : _start,
                child: const Text('Mulai'),
              ),
              ElevatedButton(
                onPressed: _isRunning ? _stop : null,
                child: const Text('Hentikan'),
              ),
              ElevatedButton(
                onPressed: _reset,
                child: const Text('Reset'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _streamController.close();
    super.dispose();
  }
}