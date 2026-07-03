import 'dart:async';
import 'dart:math';

import '../models/stock_model.dart';
import '../models/notification_model.dart';

class StreamService {
  final Random _random = Random();

  final StreamController<Stock> stockController =
      StreamController<Stock>.broadcast();

  final StreamController<NotificationData> notificationController =
      StreamController<NotificationData>();

  final StreamController<String> logController =
      StreamController<String>.broadcast();

  void startSimulation() {
    _simulateStock();
  }

  void _simulateStock() {
    const stocks = [
      "BBCA",
      "BBRI",
      "TLKM",
      "ASII",
      "BMRI"
    ];

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 2));

      final stock = Stock(
        name: stocks[_random.nextInt(stocks.length)],
        price: 5000 + _random.nextDouble() * 5000,
        change: (_random.nextDouble() * 10) - 5,
      );

      stockController.add(stock);

      logController.add(
        "Harga ${stock.name} diperbarui",
      );

      return true;
    });
  }

  void sendNotification(String message) {
    notificationController.add(
      NotificationData(
        title: "Notifikasi",
        message: message,
      ),
    );

    logController.add(
      "Notifikasi dikirim",
    );
  }

  void dispose() {
    stockController.close();
    notificationController.close();
    logController.close();
  }
}