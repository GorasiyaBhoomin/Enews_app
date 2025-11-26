import 'package:flutter/material.dart';
import 'services/remote_services.dart';

class DebugView extends StatefulWidget {
  const DebugView({Key? key}) : super(key: key);

  @override
  State<DebugView> createState() => _DebugViewState();
}

class _DebugViewState extends State<DebugView> {
  String _apiStatus = 'Not checked';
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _checkApiStatus();
  }

  Future<void> _checkApiStatus() async {
    setState(() {
      _apiStatus = 'Checking...';
      _isChecking = true;
    });

    try {
      // Try to fetch a small amount of news to test the API
      final newsService = NewsService();
      final response = await newsService.fetchNews(page: 1);
      setState(() {
        _apiStatus = response.news.isNotEmpty
            ? 'API working properly'
            : 'API returned empty response';
        _isChecking = false;
      });
    } catch (e) {
      setState(() {
        _apiStatus = 'API Error: $e';
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
<<<<<<< HEAD
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16.0, bottom: 14.0),
              title: const Text('Debug Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
                  _buildInfoCard(
                    'API Status',
                    _apiStatus,
                    _apiStatus.contains('working') ? Icons.check_circle : Icons.error,
                    _apiStatus.contains('working') ? Colors.green : 
                      _apiStatus == 'Checking...' ? Colors.orange : Colors.red,
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _isChecking ? null : _checkApiStatus,
                      icon: _isChecking 
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ) 
                          : const Icon(Icons.refresh),
                      label: Text(_isChecking ? 'Checking...' : 'Refresh Status'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
=======
      appBar: AppBar(
        title: const Text('Debug Information'),
        backgroundColor: const Color(0xFF6366F1),
>>>>>>> 6ac05e39957e35a5643233d8123e06309a4cf559
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
<<<<<<< HEAD
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(fontSize: 16, color: color),
=======
            _buildInfoCard(
              'API Status',
              _apiStatus,
              _apiStatus.contains('working') ? Icons.check_circle : Icons.error,
              _apiStatus.contains('working') ? Colors.green : 
                _apiStatus == 'Checking...' ? Colors.orange : Colors.red,
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton.icon(
                onPressed: _isChecking ? null : _checkApiStatus,
                icon: _isChecking 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ) 
                    : const Icon(Icons.refresh),
                label: Text(_isChecking ? 'Checking...' : 'Refresh Status'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
>>>>>>> 6ac05e39957e35a5643233d8123e06309a4cf559
            ),
          ],
        ),
      ),
    );
  }
<<<<<<< HEAD
=======

  Widget _buildInfoCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(fontSize: 16, color: color),
            ),
          ],
        ),
      ),
    );
  }
>>>>>>> 6ac05e39957e35a5643233d8123e06309a4cf559
}