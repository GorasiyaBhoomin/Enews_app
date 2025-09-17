import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:news_app/data/models/news_response.dart';
import 'package:news_app/services/remote_services.dart';
import 'dart:async';

class NewsScreen extends StatefulWidget {
  final bool fetchLatestNews;
  final String? category;
  final String? region;
  final String? language;

  const NewsScreen({
    Key? key,
    required this.fetchLatestNews,
    this.category,
    this.region,
    this.language,
  }) : super(key: key);

  @override
  _NewsScreenState createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  List<NewsItem> _newsList = []; // Holds all fetched news items
  bool _isLoading = false; // Indicates if data is being loaded
  bool _hasMore = true; // Indicates if there are more items to load
  int _currentPage = 0;
  bool loadingMoreError = false; // Indicates if there was an error loading more
  final ScrollController _scrollController = ScrollController();
  Timer? _debounceTimer; // Add debouncing timer
  Timer? _autoRefreshTimer; // Periodic auto refresh

  @override
  void initState() {
    super.initState();
    _fetchNews();
    _scrollController.addListener(_onScroll);
    // Auto refresh every 5 minutes to keep content fresh
    _autoRefreshTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (!mounted) return;
      // Reset and refetch first page
      setState(() {
        _newsList = [];
        _currentPage = 0;
        _hasMore = true;
      });
      _fetchNews();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debounceTimer?.cancel(); // Cancel timer on dispose
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchNews() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
      loadingMoreError = false;
    });

    try {
      // Only increment page when fetching, not after adding to list
      final int fetchPage = _currentPage + 1;
      NewsResponse response;
      if (widget.fetchLatestNews) {
        response = await NewsService().fetchNews(Page: fetchPage);
      } else {
        response = await NewsSearch().fetchNews(
          category: widget.category,
          region: widget.region,
          page: fetchPage,
          language: widget.language,
        );
      }

      if (mounted) {
        setState(() {
          if (response.news.isNotEmpty) {
            _newsList.addAll(response.news);
            _currentPage = fetchPage;

            if (response.news.length < 10) {
              _hasMore = false;
            }
          } else {
            _hasMore = false;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loadingMoreError = true;
        });
      }
      print('Error fetching news: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onScroll() {
    if (_isLoading || !_hasMore || loadingMoreError) return;
    // Cancel previous timer
    _debounceTimer?.cancel();
    // Debounce scroll triggers to avoid excessive requests
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (!_scrollController.hasClients) return;
      final position = _scrollController.position;
      if (position.pixels >= position.maxScrollExtent - 200) {
        _fetchNews();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle()),
      ),
      body: _newsList.isEmpty && _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              controller: _scrollController,
              itemCount: _newsList.length + (_hasMore || loadingMoreError ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _newsList.length) {
                  if (_isLoading) {
                    return const Center(child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ));
                  } else if (loadingMoreError) {
                    return SizedBox(
                      height: 100,
                      child: Center(
                        child: ElevatedButton(
                          onPressed: _fetchNews,
                          child: const Text("Retry"),
                        ),
                      ),
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                }
                final newsItem = _newsList[index];
                // Guard against null/invalid images by normalizing here as well
                final String? imageUrl = (newsItem.image != null && newsItem.image != 'None' && newsItem.image!.startsWith('http'))
                    ? newsItem.image
                    : null;
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            NewsDetailScreen(newsItem: newsItem),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (imageUrl != null) ...[
                          CachedNetworkImage(
                            imageUrl: imageUrl,
                            width: MediaQuery.of(context).size.width,
                            height: 250,
                            fit: BoxFit.cover,
                            filterQuality: FilterQuality.low,
                            memCacheHeight: 600,
                            memCacheWidth: 1200,
                            placeholder: (context, url) => const SizedBox(
                              height: 250,
                              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                            ),
                            errorWidget: (context, url, error) => Image.asset(
                              "assets/logo_image.png",
                              width: MediaQuery.of(context).size.width,
                              height: 250,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ] else ...[
                          Image.asset(
                            "assets/logo_image.png",
                            width: MediaQuery.of(context).size.width,
                            height: 250,
                            fit: BoxFit.cover,
                          ),
                        ],
                        Text(
                          newsItem.title,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          newsItem.description,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w300),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            Expanded(child: Text("Author: ${newsItem.author}")),
                            Expanded(
                              child:
                                  Text("Published: ${newsItem.formattedDate}"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  String _getTitle() {
    if (widget.category != null) {
      return 'News for ${widget.category}';
    } else if (widget.region != null) {
      return 'News for ${widget.region}';
    } else if (widget.language != null) {
      return 'News for ${widget.language}';
    } else {
      return 'Latest News';
    }
  }
}

class NewsDetailScreen extends StatelessWidget {
  final NewsItem newsItem;

  const NewsDetailScreen({Key? key, required this.newsItem}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(newsItem.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            (newsItem.image != null && newsItem.image != "None")
                ? CachedNetworkImage(
                    imageUrl: newsItem.image!,
                    width: MediaQuery.of(context).size.width,
                    height: 250,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.low,
                    memCacheHeight: 600,
                    memCacheWidth: 1200,
                    placeholder: (context, url) => const SizedBox(
                      height: 250,
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                    errorWidget: (context, url, error) => Image.asset(
                      "assets/logo_image.png",
                      width: MediaQuery.of(context).size.width,
                      height: 250,
                      fit: BoxFit.cover,
                    ),
                  )
                : Image.asset(
                    "assets/logo_image.png",
                    width: MediaQuery.of(context).size.width,
                    height: 250,
                    fit: BoxFit.cover,
                  ),
            const SizedBox(height: 10),
            Text(
              newsItem.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              newsItem.description,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 10),
            Text('Author: ${newsItem.author}', style: const TextStyle(fontSize: 16)),
            Text('Published:  ${newsItem.formattedDate}',
                style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}