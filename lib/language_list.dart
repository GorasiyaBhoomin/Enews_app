import 'package:flutter/material.dart';
import 'latest_news.dart';
import 'package:news_app/services/remote_services.dart';

class LanguageListScreen extends StatefulWidget {
  const LanguageListScreen({Key? key}) : super(key: key);

  @override
  State<LanguageListScreen> createState() => _LanguageListScreenState();
}

class _LanguageListScreenState extends State<LanguageListScreen> {
  late Future<List<MapEntry<String, dynamic>>> _futureLanguages;

  @override
  void initState() {
    super.initState();
    _futureLanguages = LanguageService().fetchLanguages();
  }

  @override
  Widget build(BuildContext context) {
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
              title:  
              Text(
                'Language', 
                 style: Theme.of(context).appBarTheme.titleTextStyle,
                 ),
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
          FutureBuilder<List<MapEntry<String, dynamic>>>(
            future: _futureLanguages,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
              } else if (snapshot.hasError) {
                return SliverFillRemaining(
                    child: Center(
                        child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${snapshot.error}'),
                    MaterialButton(
                      child: const Text("Retry"),
                      onPressed: () {
                        setState(() {
                          _futureLanguages = LanguageService().fetchLanguages();
                        });
                      },
                    )
                  ],
                )));
              } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                final List<MapEntry<String, dynamic>> languages = snapshot.data!;
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return ListTile(
                        title: Text(languages[index].key, style: const TextStyle(fontSize: 18)),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NewsScreen(
                                fetchLatestNews: false,
                                language: languages[index].value.toString(),
                              ),
                            ),
                          );
                        },
                      );
                    },
                    childCount: languages.length,
                  ),
                );
              } else {
                return const SliverFillRemaining(child: Center(child: Text('No languages available')));
              }
            },
          ),
        ],
      ),
    );
  }
}
