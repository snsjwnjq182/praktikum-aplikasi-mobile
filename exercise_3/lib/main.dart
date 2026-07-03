import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const ChatApp());
}

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Simulasi Fitur Chat Stream',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ChatPage(),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  // 1. BROADCAST STREAM: Untuk mengirim pesan ke banyak listener sekaligus
  final StreamController<String> _messageBroadcastController = StreamController<String>.broadcast();

  // 2. SINGLE-SUBSCRIPTION STREAM: Untuk status user (Hanya boleh 1 listener utama)
  final StreamController<String> _statusController = StreamController<String>();

  // 3. TYPING INDICATOR STREAM: Aliran data boolean real-time untuk status mengetik
  final StreamController<bool> _typingController = StreamController<bool>();

  final TextEditingController _inputController = TextEditingController();
  
  bool _currentStatusOnline = false;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    // Kirim status awal ke single-subscription stream
    scheduleMicrotask(() {
      _statusController.add("Offline");
    });
  }

  // Method mengirim pesan ke broadcast stream
  void _sendMessage() {
    if (_inputController.text.trim().isEmpty) return;
    
    _messageBroadcastController.add(_inputController.text.trim());
    _inputController.clear();
    
    // Hentikan status mengetik segera setelah pesan terkirim
    _typingController.add(false);
  }

  // Mengatur trigger indikator "Sedang Mengetik" ketika user berinteraksi dengan keyboard
  void _onTextChanged(String text) {
    _typingController.add(text.isNotEmpty);

    // Otomatis hilangkan status mengetik jika user berhenti mengetik selama 2 detik
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () {
      _typingController.add(false);
    });
  }

  // Mengubah status online/offline
  void _toggleStatus() {
    setState(() {
      _currentStatusOnline = !_currentStatusOnline;
    });
    String status = _currentStatusOnline ? "Online" : "Offline";
    _statusController.add(status);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulasi Stream Chat'),
        backgroundColor: Colors.teal,
        actions: [
          // Tombol simulasi mengubah status user
          IconButton(
            icon: Icon(_currentStatusOnline ? Icons.cloud_done : Icons.cloud_off),
            tooltip: "Ubah Status User",
            onPressed: _toggleStatus,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // =================================================================
            // FITUR 2: SINGLE-SUBSCRIPTION STREAM (STATUS USER)
            // =================================================================
            Card(
              color: Colors.amber.shade50,
              child: Padding(
  padding: const EdgeInsets.all(12),
  child: StreamBuilder<String>(
                  stream: _statusController.stream,
                  builder: (context, snapshot) {
                    final status = snapshot.data ?? "Memuat...";
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Status User (Single-Sub): ",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: status == "Online" ? Colors.green : Colors.grey,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            status,
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // =================================================================
            // FITUR 1: BROADCAST STREAM (DILIHAT OLEH MULTIPLE WIDGET)
            // =================================================================
            const Text(
              "Dua Widget Berbeda Mendengarkan Broadcast Stream yang Sama:",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Row(
                children: [
                  // Listener Widget 1
                  Expanded(
                    child: _buildChatDisplayBox(
                      title: "Widget Listener 1",
                      stream: _messageBroadcastController.stream,
                      color: Colors.teal.shade50,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Listener Widget 2
                  Expanded(
                    child: _buildChatDisplayBox(
                      title: "Widget Listener 2",
                      stream: _messageBroadcastController.stream,
                      color: Colors.purple.shade50,
                    ),
                  ),
                ],
              ),
            ),

            // =================================================================
            // FITUR 3: TYPING INDICATOR
            // =================================================================
            StreamBuilder<bool>(
              stream: _typingController.stream,
              initialData: false,
              builder: (context, snapshot) {
                final isTyping = snapshot.data ?? false;
                return Container(
                  height: 30,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 8),
                  child: isTyping
                      ? const Text(
                          " seseorang sedang mengetik...",
                          style: TextStyle(fontStyle: FontStyle.italic, color: Colors.teal, fontWeight: FontWeight.bold),
                        )
                      : const SizedBox.shrink(),
                );
              },
            ),

            // INPUT AREA
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    onChanged: _onTextChanged,
                    decoration: const InputDecoration(
                      hintText: 'Tulis pesan simulasi...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget untuk membuat kotak penampil pesan StreamBuilder
  Widget _buildChatDisplayBox({
    required String title,
    required Stream<String> stream,
    required Color color,
  }) {
    // Kita butuh sebuah List lokal per widget untuk menampung riwayat data stream yang lewat
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black12),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const Divider(),
          Expanded(
            child: _StreamMessageHistoryList(stream: stream),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageBroadcastController.close();
    _statusController.close();
    _typingController.close();
    _inputController.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }
}

// Widget Stateful pendamping khusus untuk merekam histori dari StreamBuilder
class _StreamMessageHistoryList extends StatefulWidget {
  final Stream<String> stream;
  const _StreamMessageHistoryList({required this.stream});

  @override
  State<_StreamMessageHistoryList> createState() => _StreamMessageHistoryListState();
}

class _StreamMessageHistoryListState extends State<_StreamMessageHistoryList> {
  final List<String> _history = [];
  StreamSubscription<String>? _subscription;

  @override
  void initState() {
    super.initState();
    // Dengarkan stream dan simpan ke list internal widget ini
    _subscription = widget.stream.listen((message) {
      setState(() {
        _history.add(message);
      });
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_history.isEmpty) {
      return const Center(child: Text("Belum ada pesan", style: TextStyle(fontSize: 11, color: Colors.grey)));
    }
    return ListView.builder(
      itemCount: _history.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 2),
          child: Padding(
            padding: const EdgeInsets.all(6.0),
            child: Text(_history[index], style: const TextStyle(fontSize: 12)),
          ),
        );
      },
    );
  }
}