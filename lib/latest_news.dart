// ...imports...

import 'package:news_app/data/models/news_response.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:news_app/services/remote_services.dart';
import 'dart:async';
// Helper to extract first image from HTML description
String? _extractFirstImageFromHtml(String? html) {
  if (html == null || html.isEmpty) return null;
  try {
    final RegExp imgTag = RegExp("<img[^>]+src=['\"]([^'\"]+)['\"]", caseSensitive: false);
    final match = imgTag.firstMatch(html);
    if (match != null && match.groupCount >= 1) {
      final candidate = match.group(1);
      if (candidate != null && candidate.isNotEmpty) return candidate;
    }
    final RegExp dataSrc = RegExp("data-src=['\"]([^'\"]+)['\"]", caseSensitive: false);
    final match2 = dataSrc.firstMatch(html);
    if (match2 != null && match2.groupCount >= 1) {
      final candidate = match2.group(1);
      if (candidate != null && candidate.isNotEmpty) return candidate;
    }
  } catch (_) {}
  return null;
}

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
  List<NewsItem> _newsList = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 0;
  bool loadingMoreError = false;
  final ScrollController _scrollController = ScrollController();
  Timer? _debounceTimer;
  Timer? _autoRefreshTimer;

  bool get _isContextValid => mounted && context.mounted;
  bool get _isConnected => true;

  @override
  void initState() {
    super.initState();
    _fetchNews();
    _scrollController.addListener(_onScroll);

    _autoRefreshTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (!mounted) return;
      if (_isConnected) {
        setState(() {
          _newsList = [];
          _currentPage = 0;
          _hasMore = true;
        });
        _fetchNews();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debounceTimer?.cancel();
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
      final int fetchPage = _currentPage + 1;
      NewsResponse response;

      response = await NewsService().fetchNews(
        page: fetchPage,
        category: widget.category,
        region: widget.region,
        language: widget.language,
      ).timeout(const Duration(seconds: 30),
        onTimeout: () => throw Exception('Request timed out. Please try again.'));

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

        String errorMessage = 'Something went wrong. Please try again.';
        if (e.toString().contains('timeout')) {
          errorMessage = 'Request timed out. Please try again.';
        } else if (e.toString().contains('API key')) {
          errorMessage = 'Authentication error. Please try again later.';
        } else if (e.toString().contains('Failed to load news')) {
          errorMessage = 'Unable to load content. Please try again.';
        }

        if (_isContextValid) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
      debugPrint('Error fetching news: $e');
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
    _debounceTimer?.cancel();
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
<<<<<<< HEAD
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16.0, bottom: 14.0),
              title: Text(_getTitle(), style: Theme.of(context).appBarTheme.titleTextStyle),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? const [Color(0xFF2D2D2D), Color(0xFF1F1F1F)]
                        : [const Color(0xFF6366F1).withOpacity(0.1), Colors.white],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(8.0),
            sliver: _buildBodySliver(),
          ),
        ],
      ),
    );
  }

  Widget _buildBodySliver() {
    if (_newsList.isEmpty && _isLoading) {
      return SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
    }

    if (_newsList.isEmpty && loadingMoreError) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'Unable to load news',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Please try again later', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  _fetchNews();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    // Build a SliverList for news items
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index == _newsList.length) {
            if (_isLoading) {
              return const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(child: CircularProgressIndicator()),
              );
            } else if (loadingMoreError) {
              return SizedBox(
                height: 100,
                child: Center(
                  child: ElevatedButton(
                    onPressed: _fetchNews,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Retry"),
                  ),
                ),
              );
            } else {
              return const SizedBox.shrink();
            }
          }

          final newsItem = _newsList[index];
          String? imageUrl;
          if (newsItem.image != null && newsItem.image != 'None' && newsItem.image!.startsWith('http')) {
            imageUrl = newsItem.image;
          }
          if (imageUrl == null && newsItem.description.isNotEmpty) {
            imageUrl = _extractFirstImageFromHtml(newsItem.description);
          }

          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NewsDetailScreen(newsItem: newsItem),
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
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    newsItem.description,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w300),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(child: Text("Author: ${newsItem.author}")),
                      Expanded(child: Text("Published: ${newsItem.formattedDate}")),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
        childCount: _newsList.length + (_hasMore || loadingMoreError ? 1 : 0),
      ),
=======
      appBar: AppBar(
        title: Text(_getTitle()),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_newsList.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_newsList.isEmpty && loadingMoreError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Unable to load news',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Please try again later', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                _fetchNews();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: _newsList.length + (_hasMore || loadingMoreError ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _newsList.length) {
          if (_isLoading) {
            return const Center(
                child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ));
          } else if (loadingMoreError) {
            return SizedBox(
              height: 100,
              child: Center(
                child: ElevatedButton(
                  onPressed: _fetchNews,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Retry"),
                ),
              ),
            );
          } else {
            return const SizedBox.shrink();
          }
        }

        final newsItem = _newsList[index];
        String? imageUrl;
        if (newsItem.image != null && newsItem.image != 'None' && newsItem.image!.startsWith('http')) {
          imageUrl = newsItem.image;
        }
        // Fallback: try to extract from description HTML if image is missing
        if (imageUrl == null && newsItem.description.isNotEmpty) {
          imageUrl = _extractFirstImageFromHtml(newsItem.description);
        }
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NewsDetailScreen(newsItem: newsItem),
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
                      child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2)),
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
                      child: Text("Published: ${newsItem.formattedDate}"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
>>>>>>> 6ac05e39957e35a5643233d8123e06309a4cf559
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
    final String? imageUrl = (newsItem.image != null &&
            newsItem.image != "None" &&
            newsItem.image!.startsWith('http'))
        ? newsItem.image
        : null;
<<<<<<< HEAD
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16.0, bottom: 14.0),
              title: Text(newsItem.title, style: Theme.of(context).appBarTheme.titleTextStyle),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? const [Color(0xFF2D2D2D), Color(0xFF1F1F1F)]
                        : [const Color(0xFF6366F1).withOpacity(0.1), Colors.white],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (imageUrl != null)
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
                    )
                  else
                    Image.asset(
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
                  Text('Published: ${newsItem.formattedDate}', style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
        ],
=======
    return Scaffold(
      appBar: AppBar(
        title: Text(newsItem.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl != null)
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
              )
            else
              Image.asset(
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
            Text('Author: ${newsItem.author}',
                style: const TextStyle(fontSize: 16)),
            Text('Published: ${newsItem.formattedDate}',
                style: const TextStyle(fontSize: 16)),
          ],
        ),
>>>>>>> 6ac05e39957e35a5643233d8123e06309a4cf559
      ),
    );
  }
}