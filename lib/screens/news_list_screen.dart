import 'dart:math' as console;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:news_app/data/dioService.dart';
import '../widgets/news_card.dart';
import 'news_detail_screen.dart';

class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key});

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  List articles = [];
  String currentState = 'init';
  final _searchController = TextEditingController();
  @override
  void initState() {
    super.initState();
    fetchArticles(searchedItem: 'Egypt');
  }

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (mounted) setState(() {});
  }

  Future<void> fetchArticles({required String searchedItem}) async {
    setState(() {
      currentState = 'loading';
    });
    try {
      final response = await DioService().getNews(searchedItem: searchedItem);
      setState(() {
        articles = response['articles'] as List;
        currentState = 'success';
      });
      print('respons ${response['articles']?.length}');
    } catch (e) {
      setState(() {
        currentState = 'error';
        articles = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Top News'),
            SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hint: Text(
                    'Type to search..',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  suffix: IconButton(
                    icon: Icon(Icons.search),
                    iconSize: 32,
                    onPressed: () {
                      fetchArticles(searchedItem: _searchController.text);
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        color: scheme.primary,
        onRefresh: _refresh,
        child: currentState == 'init'
            ? Center(
                child: Text(
                  'Welcome to news app , please click "Get News" button to see todays news ',
                ),
              )
            : currentState == 'loading'
            ? const Center(child: CircularProgressIndicator())
            : currentState == 'error'
            ? Center(
                child: Text(
                  'Failed to load articles.\nPlease try again later.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              )
            : currentState == 'success'
            ? articles.isEmpty
                  ? Center(
                      child: Text(
                        'No articles found for the searched item.',
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          for (int i = 0; i < articles.length; i++)
                            NewsCard(
                              id: articles[i]['source']?['id'] ?? 'no-id',
                              title: articles[i]['title'] ?? 'No title',
                              description:
                                  articles[i]['description'] ??
                                  'No description',
                              imageUrl:
                                  articles[i]['urlToImage'] ??
                                  'https://via.placeholder.com/150',
                              source:
                                  articles[i]['source']?['name'] ??
                                  'Unknown Source',
                              publishedAt:
                                  DateTime.tryParse(
                                    articles[i]['publishedAt'] ?? '',
                                  ) ??
                                  DateTime.now(),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        NewsDetailScreen(article: articles[i]),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    )
            : Container(),
      ),
    );
  }
}
