import 'package:flutter/material.dart';

import '../models/stock_model.dart';
import '../models/notification_model.dart';
import '../services/stream_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final StreamService service = StreamService();

  Stock? stock;
  NotificationData? notification;
  final List<String> logs = [];

  @override
  void initState() {
    super.initState();

    service.startSimulation();

    service.stockController.stream.listen((value) {
      setState(() {
        stock = value;
      });
    });

    service.notificationController.stream.listen((value) {
      setState(() {
        notification = value;
      });
    });

    service.logController.stream.listen((value) {
      setState(() {
        logs.insert(0, value);

        if (logs.length > 15) {
          logs.removeLast();
        }
      });
    });
  }

  @override
  void dispose() {
    service.dispose();
    super.dispose();
  }

  Widget buildCard({
    required String title,
    required Widget child,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Realtime Dashboard"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [

            buildCard(
              title: "📈 Harga Saham",
              child: stock == null
                  ? const Text("Menunggu data...")
                  : Column(
                      children: [
                        Text(stock!.name),
                        Text(
                          "Rp ${stock!.price.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "${stock!.change.toStringAsFixed(2)} %",
                        ),
                      ],
                    ),
            ),

            buildCard(
              title: "🔔 Notifikasi",
              child: notification == null
                  ? const Text("Belum ada notifikasi")
                  : Text(notification!.message),
            ),

            ElevatedButton(
              onPressed: () {
                service.sendNotification(
                  "Ada pembaruan sistem",
                );
              },
              child: const Text(
                "Kirim Notifikasi",
              ),
            ),

            buildCard(
              title: "📜 Activity Log",
              child: Column(
                children: logs
                    .map(
                      (e) => ListTile(
                        leading: const Icon(Icons.history),
                        title: Text(e),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}