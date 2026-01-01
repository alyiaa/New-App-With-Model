import 'package:dio/dio.dart';
import 'package:news_app/data/path.dart';

class DioService {
  final dio = Dio();
  Future<dynamic> getNews({required String searchedItem}) async {
    // https://newsapi.org/v2/everything?q=egypt&from=2025-11-30&sortBy=publishedAt&apiKey=7c07f0c86d484b30a5af1289c531cff1

    final response = await dio.get(
      '$baseUrl$newsEndpoint?q=$searchedItem&$queryString&$apiKey',
    );
    return response.data;
  }
}
