import 'dart:async';
import 'dart:math';

class NewsItem {
  final String title;
  final String source;
  final String time;

  NewsItem({required this.title, required this.source, required this.time});
}

class ConnectionException implements Exception {}
class ServerException implements Exception {}
class ParsingException implements Exception {}

class NewsService {
  final Random _random = Random();

  Stream<List<NewsItem>> getNewsStream() async* {
    while (true) {
      await Future.delayed(Duration(seconds: 10));

      if (_random.nextDouble() < 0.20) {
        int errorType = _random.nextInt(3);
        if (errorType == 0) throw ConnectionException();
        if (errorType == 1) throw ServerException();
        throw ParsingException();
      }

      if (_random.nextDouble() < 0.10) {
        yield []; 
        continue;
      }

      yield [
        NewsItem(title: "Teknologi AI Semakin Membantu Developer di Tahun 2026", source: "TechNews", time: "2 mnt lalu"),
        NewsItem(title: "Langkah Mudah Memulai Flutter untuk Pemula", source: "CodeID", time: "10 mnt lalu"),
        NewsItem(title: "Pasar Saham Global Mengalami Kenaikan Signifikan", source: "BisnisDaily", time: "1 jam lalu"),
      ];
    }
  }
}