import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart' as xml;
import 'package:news_app/data/models/news_response.dart' show NewsItem, NewsResponse;
import 'package:news_app/data/models/categoties.dart';
import 'package:news_app/data/models/language.dart';

// --- CORS SAFE GET ---
Future<http.Response> _corsAwareGet(String absoluteUrl) async {
  const headers = {'Accept': 'application/json'};
  if (!kIsWeb) {
    return await http.get(Uri.parse(absoluteUrl), headers: headers);
  }

  final List<Uri> attempts = [
    Uri.parse('https://api.allorigins.win/raw?url=${Uri.encodeComponent(absoluteUrl)}'),
    Uri.parse('https://thingproxy.freeboard.io/fetch/${absoluteUrl}'),
  ];

  http.Response? lastResponse;
  for (final uri in attempts) {
    try {
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 30));
      if (response.statusCode == 200 && response.body.trim().isNotEmpty) {
        return response;
      }
      lastResponse = response;
    } catch (_) {
      continue;
    }
  }
  if (lastResponse != null) return lastResponse;
  throw Exception('Network error: no proxy worked');
}

// --- NEWS SERVICE ---
class NewsService {
  Future<NewsResponse> fetchNews({
    int? page,
    String? category,
    String? region,
    String? language,
  }) async {
    try {
      final int pageNumber = page ?? 1;
      if (kIsWeb) {
        // On web, avoid CORS/proxy timeouts and use RSS directly
        return await _fetchRssFallback(
          page: pageNumber,
          category: category,
          region: region,
          language: language,
        );
      }
      Uri url = Uri.parse("https://api.currentsapi.services/v1/search");
      final bool isIsoCountry = region != null && RegExp(r'^[A-Za-z]{2}$').hasMatch(region);
      url = url.replace(queryParameters: {
        'apiKey': 'JC28ggolOTJE8r_qsrpMTGyVG1-S-RkE2S_LQNbESHgNh9Yb',
        if (category != null && category.isNotEmpty) 'category': category,
        'page_number': pageNumber.toString(),
        'page_size': '10',
        if (isIsoCountry) 'country': region.toUpperCase(),
        if (language != null && language.isNotEmpty) 'language': language,
      });
      final response = await _corsAwareGet(url.toString());
      debugPrint('Currents API response: Status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final status = (jsonData['status'] ?? 'ok').toString().toLowerCase();
        debugPrint('API Status: $status');
        
        if (status != 'ok') {
          if (response.statusCode == 429 || status == 'error') {
            debugPrint('API quota exceeded or error, falling back to RSS');
            // fallback if API quota exceeded
            return await _fetchRssFallback(
              page: pageNumber,
              category: category,
              region: region,
              language: language,
            );
          }
          throw Exception('API error: ${jsonData['message'] ?? 'Unknown error'}');
        }
        
        // Process the response to ensure images are valid
        final newsResponse = NewsResponse.fromJson(jsonData);
        debugPrint('API returned ${newsResponse.news.length} news items');
        
        // Log image URLs for debugging
        for (final news in newsResponse.news) {
          if (news.image != null) {
            debugPrint('API Image: ${news.title} -> ${news.image}');
          }
        }
        
        return newsResponse;
      } else {
        debugPrint('API failed with status ${response.statusCode}, falling back to RSS');
        // fallback on failure
        return await _fetchRssFallback(
          page: pageNumber,
          category: category,
          region: region,
          language: language,
        );
      }
    } catch (e) {
      if (e is SocketException) throw Exception('No Internet');
      return await _fetchRssFallback(
        page: page ?? 1,
        category: category,
        region: region,
        language: language,
      );
    }
  }
}

// --- CATEGORY SERVICE ---
class CategoryService {
  Future<CategoryModel> fetchCategory() async {
    final url =
        'https://api.currentsapi.services/v1/available/categories?apiKey=JC28ggolOTJE8r_qsrpMTGyVG1-S-RkE2S_LQNbESHgNh9Yb';
    final response = await _corsAwareGet(url);

    if (response.statusCode == 200) {
      return CategoryModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load categories');
  }
}

// --- NEWS SEARCH (by category/region/language) ---
class NewsSearch {
  Future<NewsResponse> fetchNews({
    String? category,
    String? region,
    String? language,
    int page = 1,
  }) async {
    // Try Currents first; if it fails or quota exceeded, fall back to RSS
    try {
      if (kIsWeb) {
        return await _fetchRssFallback(
          page: page,
          category: category,
          region: region,
          language: language,
        );
      }
      Uri url = Uri.parse('https://api.currentsapi.services/v1/search');

      final bool isIsoCountry = region != null && RegExp(r'^[A-Za-z]{2}$').hasMatch(region);

      url = url.replace(queryParameters: {
        'apiKey': 'JC28ggolOTJE8r_qsrpMTGyVG1-S-RkE2S_LQNbESHgNh9Yb',
        if (category != null) 'category': category,
        'page_number': page.toString(),
        'page_size': '10',
  if (isIsoCountry) 'country': region.toUpperCase(),
        if (language != null) 'language': language,
      });

      final response = await _corsAwareGet(url.toString());

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final status = (data['status'] ?? 'ok').toString().toLowerCase();
        if (status != 'ok') {
          // Quota or error -> RSS
          return await _fetchRssFallback(
            page: page,
            category: category,
            region: region,
            language: language,
          );
        }
        return NewsResponse.fromJson(data);
      }
      // Non-200 -> RSS
      return await _fetchRssFallback(
        page: page,
        category: category,
        region: region,
        language: language,
      );
    } catch (_) {
      // Network/timeout -> RSS
      return await _fetchRssFallback(
        page: page,
        category: category,
        region: region,
        language: language,
      );
    }
  }
}

// --- REGION SERVICE ---
class RegionService {
  Future<List<MapEntry<String, dynamic>>> fetchRegions() async {
    final url =
        'https://api.currentsapi.services/v1/available/regions?apiKey=JC28ggolOTJE8r_qsrpMTGyVG1-S-RkE2S_LQNbESHgNh9Yb';
    final response = await _corsAwareGet(url);
    debugPrint('Region API response: Status: ${response.statusCode} Body: ${response.body}');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['regions'] is Map<String, dynamic>) {
        return (data['regions'] as Map<String, dynamic>).entries.toList();
      } else {
        debugPrint('Unexpected regions format: ${data['regions']}');
        return [];
      }
    }
    throw Exception('Failed to fetch regions');
  }
}

// --- LANGUAGE SERVICE ---
class LanguageService {
  final String _baseUrl = 'https://api.currentsapi.services/v1/available/languages';
  final String _apiKey = 'JC28ggolOTJE8r_qsrpMTGyVG1-S-RkE2S_LQNbESHgNh9Yb';

  Future<List<MapEntry<String, dynamic>>> fetchLanguages() async {
    final url = '$_baseUrl?apiKey=$_apiKey';
    final response = await _corsAwareGet(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['languages'] as Map<String, dynamic>).entries.toList();
    }
    throw Exception('Failed to fetch languages');
  }
}

// --- IMAGE HELPER ---
String? _extractFirstImageFromHtmlLocal(String? html) {
  if (html == null || html.isEmpty) return null;
  try {
    // Try multiple image patterns
    final patterns = [
      RegExp('<img[^>]+src=["\']([^"\']+)["\']', caseSensitive: false),
      RegExp('data-src=["\']([^"\']+)["\']', caseSensitive: false),
      RegExp('<img[^>]+data-lazy-src=["\']([^"\']+)["\']', caseSensitive: false),
      RegExp('<img[^>]+data-original=["\']([^"\']+)["\']', caseSensitive: false),
    ];
    
    for (final pattern in patterns) {
      final match = pattern.firstMatch(html);
      if (match != null) {
        final imageUrl = match.group(1);
        if (imageUrl != null && _isValidImageUrl(imageUrl)) {
          debugPrint('Found image URL: $imageUrl');
          return imageUrl;
        }
      }
    }
  } catch (e) {
    debugPrint('Error extracting image: $e');
  }
  return null;
}

// --- IMAGE URL VALIDATOR ---
bool _isValidImageUrl(String url) {
  if (url.isEmpty) return false;
  
  // Clean up the URL
  url = url.trim();
  
  // Check if it's a valid HTTP/HTTPS URL
  if (!url.startsWith('http://') && !url.startsWith('https://')) {
    return false;
  }
  
  // Check for common image extensions
  final imageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'];
  final lowerUrl = url.toLowerCase();
  
  // If it has an extension, check if it's an image
  if (imageExtensions.any((ext) => lowerUrl.contains(ext))) {
    return true;
  }
  
  // If no extension, it might still be a valid image URL (e.g., from CDNs)
  // Allow it but log for debugging
  debugPrint('Image URL without clear extension: $url');
  return true;
}

// --- PLACEHOLDER IMAGE GENERATOR ---
String? _generatePlaceholderImageUrl(String? category) {
  if (category == null) return null;
  
  // Use Unsplash for better-looking placeholder images
  final categoryMap = {
    'business': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=300&fit=crop&crop=faces',
    'entertainment': 'https://images.unsplash.com/photo-1489599808417-8b4b4b4b4b4b?w=400&h=300&fit=crop&crop=faces',
    'health': 'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&h=300&fit=crop&crop=faces',
    'science': 'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=400&h=300&fit=crop&crop=faces',
    'sports': 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400&h=300&fit=crop&crop=faces',
    'technology': 'https://images.unsplash.com/photo-1518709268805-4e9042af2176?w=400&h=300&fit=crop&crop=faces',
    'general': 'https://images.unsplash.com/photo-1504711434969-e33886168f5c?w=400&h=300&fit=crop&crop=faces',
    'world': 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&h=300&fit=crop&crop=faces',
  };
  
  return categoryMap[category.toLowerCase()] ?? 
         'https://images.unsplash.com/photo-1504711434969-e33886168f5c?w=400&h=300&fit=crop&crop=faces';
}

// --- GOOGLE NEWS IMAGE EXTRACTION ---
String? _tryGoogleNewsImageExtraction(String title, String link) {
  try {
    // Google News often uses specific image patterns
    // Try to construct image URL from the article link
    if (link.contains('news.google.com')) {
      // Extract article ID from Google News URL
      final uri = Uri.parse(link);
      final segments = uri.pathSegments;
      
      if (segments.length > 1) {
        // Try different Google News image URL patterns
        final articleId = segments.last;
        final possibleUrls = [
          'https://lh3.googleusercontent.com/proxy/$articleId',
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:$articleId',
          'https://t0.gstatic.com/images?q=tbn:$articleId',
        ];
        
        // Return the first valid-looking URL (we can't validate without making requests)
        return possibleUrls.first;
      }
    }
    
    // Try to extract from title for other news sources
    final titleWords = title.toLowerCase().split(' ');
    if (titleWords.contains('breaking') || titleWords.contains('urgent')) {
      return 'https://via.placeholder.com/400x300/EF4444/FFFFFF?text=Breaking';
    }
    
  } catch (e) {
    debugPrint('Error in Google News image extraction: $e');
  }
  
  return null;
}

// --- HTML STRIPPER ---
String _stripHtmlToPlain(String? html) {
  if (html == null || html.isEmpty) return '';
  String text = html
      .replaceAll(RegExp(r'<[^>]+>'), ' ') // remove tags
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'");
  text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  return text;
}
// --- RSS FALLBACK ---
Future<NewsResponse> _fetchRssFallback({
  int page = 1,
  String? category,
  String? region,
  String? language,
}) async {
  // Try multiple news sources for better image support
  final newsSources = [
    _buildGoogleNewsUrl(category, region, language),
    _buildBBCNewsUrl(category),
    _buildCNNNewsUrl(category),
  ];
  
  for (final feedUrl in newsSources) {
    try {
      final resp = await _corsAwareGet(feedUrl);
      if (resp.statusCode == 200 && resp.body.trim().isNotEmpty) {
        return _parseRssResponse(resp.body, category, region, language);
      }
    } catch (e) {
      debugPrint('Failed to fetch from $feedUrl: $e');
      continue;
    }
  }
  
  throw Exception("All RSS sources failed");
}

// --- BUILD GOOGLE NEWS URL ---
String _buildGoogleNewsUrl(String? category, String? region, String? language) {
  String query = category?.trim().isNotEmpty == true ? category! : "top news";
  query += " when:1d";

  final params = {
    if (language != null) "hl": language,
    if (region != null) "gl": region.toUpperCase(),
  };
  final ceidCountry = (region ?? 'US').toUpperCase();
  final ceidLang = language ?? 'en';
  params['ceid'] = '$ceidCountry:$ceidLang';

  final paramsStr = params.entries.map((e) => "${e.key}=${Uri.encodeComponent(e.value)}").join("&");
  return "https://news.google.com/rss/search?q=${Uri.encodeComponent(query)}&$paramsStr";
}

// --- BUILD BBC NEWS URL ---
String _buildBBCNewsUrl(String? category) {
  final categoryMap = {
    'business': 'business',
    'technology': 'technology',
    'science': 'science',
    'health': 'health',
    'sports': 'sport',
    'entertainment': 'entertainment',
    'world': 'world',
  };
  
  final bbcCategory = categoryMap[category?.toLowerCase()] ?? 'world';
  return 'https://feeds.bbci.co.uk/news/$bbcCategory/rss.xml';
}

// --- BUILD CNN NEWS URL ---
String _buildCNNNewsUrl(String? category) {
  final categoryMap = {
    'business': 'business',
    'technology': 'technology',
    'science': 'health',
    'health': 'health',
    'sports': 'sport',
    'entertainment': 'entertainment',
    'world': 'world',
  };
  
  final cnnCategory = categoryMap[category?.toLowerCase()] ?? 'world';
  return 'https://rss.cnn.com/rss/edition_$cnnCategory.rss';
}

// --- PARSE RSS RESPONSE ---
NewsResponse _parseRssResponse(String body, String? category, String? region, String? language) {
  final doc = xml.XmlDocument.parse(body);
  final items = doc.findAllElements("item").toList();
  final paged = items.take(10);

  final newsItems = <NewsItem>[];
  for (final item in paged) {
    final title = item.getElement("title")?.text ?? "Untitled";
    final link = item.getElement("link")?.text ?? "";
    // Prefer richer HTML content when available
    final contentEncoded = item.getElement("content:encoded")?.text;
    final rawDesc = contentEncoded ?? item.getElement("description")?.text ?? "";
    final pubDate = item.getElement("pubDate")?.text ?? "";
    
    // Try multiple RSS media locations, then fallback to first <img> in HTML
    String? imageUrl = item.getElement("enclosure")?.getAttribute("url")
        ?? item.getElement("media:content")?.getAttribute("url")
        ?? item.getElement("media:thumbnail")?.getAttribute("url")
        ?? _extractFirstImageFromHtmlLocal(contentEncoded)
        ?? _extractFirstImageFromHtmlLocal(rawDesc);
    
    // Additional fallback: try to extract from title or description text
    if (imageUrl == null || !_isValidImageUrl(imageUrl)) {
      // Try to find image URLs in the text content
      final allText = "$title $rawDesc";
      imageUrl = _extractFirstImageFromHtmlLocal(allText);
    }
    
    // Try to get image from Google News image service
    if (imageUrl == null || !_isValidImageUrl(imageUrl)) {
      imageUrl = _tryGoogleNewsImageExtraction(title, link);
    }
    
    // If still no image, try to generate a placeholder based on category
    if (imageUrl == null || !_isValidImageUrl(imageUrl)) {
      imageUrl = _generatePlaceholderImageUrl(category);
    }
    
    final description = _stripHtmlToPlain(rawDesc);
    final source = item.getElement("source")?.text ?? "News";
    
    debugPrint('News item: $title');
    debugPrint('Image URL: $imageUrl');
    debugPrint('Description length: ${description.length}');
    
    newsItems.add(NewsItem(
      id: link,
      title: title,
      description: description,
      url: link,
      author: source,
      image: imageUrl,
      language: language ?? 'en',
      category: category != null ? [category] : const [],
      published: pubDate,
    ));
  }

  return NewsResponse(status: "ok", news: newsItems);
}
