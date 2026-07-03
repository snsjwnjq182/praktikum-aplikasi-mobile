import 'package:flutter/material.dart';
import 'news_service.dart'; // <--- Memanggil file service yang dibuat sebelumnya

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: NewsScreen(),
    );
  }
}
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> with SingleTickerProviderStateMixin {
  final NewsService _newsService = NewsService();
  late Stream<List<NewsItem>> _newsStream;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _initStream();
    
    _shimmerController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  void _initStream() {
    setState(() {
      _newsStream = _newsService.getNewsStream();
    });
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Aplikasi Berita Sederhana"),
        backgroundColor: Colors.blueAccent,
      ),
      body: StreamBuilder<List<NewsItem>>(
        stream: _newsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildSkeletonLoading();
          }

         if (snapshot.hasError) {
  return _buildErrorState(snapshot.error!);
}

          final newsList = snapshot.data;
          if (newsList == null || newsList.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            itemCount: newsList.length,
            itemBuilder: (context, index) {
              final item = newsList[index];
              return Card(
                margin: EdgeInsets.all(10),
                child: ListTile(
                  title: Text(item.title, style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${item.source} • ${item.time}"),
                  leading: Icon(Icons.newspaper, color: Colors.blue),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSkeletonLoading() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return ListView.builder(
          itemCount: 3,
          itemBuilder: (context, index) => Opacity(
            opacity: Tween<double>(begin: 0.3, end: 0.8).evaluate(_shimmerController),
            child: Card(
              margin: EdgeInsets.all(10),
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  children: [
                    Container(width: 50, height: 50, color: Colors.grey[300]),
                    SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(width: double.infinity, height: 15, color: Colors.grey[300]),
                          SizedBox(height: 10),
                          Container(width: 150, height: 10, color: Colors.grey[300]),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(Object error) {
    String errorMessage = "Terjadi kesalahan yang tidak diketahui.";
    IconData errorIcon = Icons.error_outline;

    if (error is ConnectionException) {
      errorMessage = "Koneksi internet terputus. Periksa Wi-Fi atau data Anda.";
      errorIcon = Icons.wifi_off;
    } else if (error is ServerException) {
      errorMessage = "Server error (500 Internal Server Error). Coba lagi nanti.";
      errorIcon = Icons.dns;
    } else if (error is ParsingException) {
      errorMessage = "Gagal memproses data dari server.";
      errorIcon = Icons.code_off;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        key: UniqueKey(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(errorIcon, size: 64, color: Colors.redAccent),
            SizedBox(height: 15),
            Text(errorMessage, textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _initStream,
              icon: Icon(Icons.refresh),
              label: Text("Retry"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.grey),
          SizedBox(height: 15),
          Text("Belum ada berita hari ini.", style: TextStyle(fontSize: 16, color: Colors.grey[600])),
          SizedBox(height: 10),
          TextButton(onPressed: _initStream, child: Text("Refresh Manual"))
        ],
      ),
    );
  }
}