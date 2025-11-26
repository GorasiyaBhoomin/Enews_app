import 'package:flutter/material.dart';
import 'latest_news.dart';
import 'package:news_app/services/remote_services.dart';

class Region extends StatefulWidget {
  const Region({Key? key}) : super(key: key);

  @override
  State<Region> createState() => _RegionState();
}

class _RegionState extends State<Region> {
  late Future<List<MapEntry<String, dynamic>>> _futureRegions;

  @override
  void initState() {
    super.initState();
    _futureRegions = RegionService().fetchRegions();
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
              title: Text('Regions', style: Theme.of(context).appBarTheme.titleTextStyle),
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
<<<<<<< HEAD
            ),
          ),
          FutureBuilder<List<MapEntry<String, dynamic>>>(
            future: _futureRegions,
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
                              _futureRegions = RegionService().fetchRegions();
                            });
                          },
                        )
                      ],
=======
              itemCount: regions.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NewsScreen(
                            fetchLatestNews: false,
                            region: regions[index].key.toString(),
                            category: null,
                            language: null,
                          ),
                        ),
                      );
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      regions[index].key,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
>>>>>>> 6ac05e39957e35a5643233d8123e06309a4cf559
                    ),
                  ),
                );
              } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                final regions = snapshot.data!;
                return SliverPadding(
                  padding: const EdgeInsets.all(8.0),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10.0,
                      mainAxisSpacing: 10.0,
                      childAspectRatio: 3,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => NewsScreen(
                                  fetchLatestNews: false,
                                  region: regions[index].key.toString(),
                                  category: null,
                                  language: null,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Text(
                              regions[index].key,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      },
                      childCount: regions.length,
                    ),
                  ),
                );
              } else {
                return const SliverFillRemaining(child: Center(child: Text('No regions available.')));
              }
            },
          ),
        ],
      ),
    );
  }
}
