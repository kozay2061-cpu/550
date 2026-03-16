import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // async လုပ်ဖို့လို
  final jsonString = await rootBundle.loadString('assets/data.json');
  final data = json.decode(jsonString);
  print(data); // console ထဲမှာ စမ်းကြည့်

  runApp(MyApp(stories: data));
}

class MyApp extends StatelessWidget {
  final List stories;
  MyApp({required this.stories});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text("My Reader App")),
        body: ListView.builder(
          itemCount: stories.length,
          itemBuilder: (context, index) {
            return ListTile(
              title: Text(stories[index]['title']),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StoryDetail(story: stories[index]),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class StoryDetail extends StatelessWidget {
  final Map story;
  StoryDetail({required this.story});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(story['title'])),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(story['content']),
      ),
    );
  }
}
ListTile(
  title: Text(stories[index]['title']),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StoryDetail(story: stories[index]),
      ),
    );
  },
);
class StoryDetail extends StatelessWidget {
  final Map story;
  StoryDetail({required this.story});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(story['title'])),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          story['content'],
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
class StoryDetail extends StatefulWidget {
  final Map story;
  StoryDetail({required this.story});

  @override
  _StoryDetailState createState() => _StoryDetailState();
}

class _StoryDetailState extends State<StoryDetail> {
  double _fontSize = 18;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.story['title'])),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                widget.story['content'],
                style: TextStyle(fontSize: _fontSize),
              ),
            ),
          ),
          Slider(
            min: 14,
            max: 30,
            value: _fontSize,
            onChanged: (newSize) {
              setState(() {
                _fontSize = newSize;
              });
            },
          ),
        ],
      ),
    );
  }
}
return MaterialApp(
  theme: ThemeData.light(),
  darkTheme: ThemeData.dark(),
  themeMode: ThemeMode.system,
  home: Scaffold(
    appBar: AppBar(title: Text("My Reader App")),
    body: StoryList(stories: stories),
  ),
);
import 'package:shared_preferences/shared_preferences.dart';

class StoryDetail extends StatefulWidget {
  final Map story;
  StoryDetail({required this.story});

  @override
  _StoryDetailState createState() => _StoryDetailState();
}

class _StoryDetailState extends State<StoryDetail> {
  double _fontSize = 18;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // Load saved position
    _loadPosition();
  }

  Future<void> _loadPosition() async {
    final prefs = await SharedPreferences.getInstance();
    final pos = prefs.getDouble(widget.story['title']) ?? 0.0;
    _scrollController.jumpTo(pos);
  }

  Future<void> _savePosition() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(widget.story['title'], _scrollController.offset);
  }

  @override
  void dispose() {
    _savePosition(); // Save when leaving
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.story['title'])),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16.0),
        child: Text(
          widget.story['content'],
          style: TextStyle(fontSize: _fontSize),
        ),
      ),
    );
  }
}
class StoryList extends StatelessWidget {
  final List stories;
  StoryList({required this.stories});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Tablet ဆိုရင် 600px ထက်ကြီးတဲ့အချိန် GridView သုံးမယ်
    final isTablet = screenWidth > 600;

    return isTablet
        ? GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // ၂ column
              childAspectRatio: 3, // အချိုးညှိ
            ),
            itemCount: stories.length,
            itemBuilder: (context, index) {
              return Card(
                child: ListTile(
                  title: Text(stories[index]['title']),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StoryDetail(story: stories[index]),
                      ),
                    );
                  },
                ),
              );
            },
          )
        : ListView.builder(
            itemCount: stories.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(stories[index]['title']),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StoryDetail(story: stories[index]),
                    ),
                  );
                },
              );
            },
          );
  }
}
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  var box = await Hive.openBox('storiesBox');

  // Try to load from local first
  List stories = box.get('stories', defaultValue: []);

  if (stories.isEmpty) {
    // If no local data, load from assets
    final jsonString = await rootBundle.loadString('assets/data.json');
    stories = json.decode(jsonString);
    await box.put('stories', stories);
  }

  runApp(MyApp(stories: stories));
}
return MaterialApp(
  theme: ThemeData(
    fontFamily: 'Pyidaungsu', // Custom font
    brightness: Brightness.light,
  ),
  darkTheme: ThemeData(
    fontFamily: 'Pyidaungsu',
    brightness: Brightness.dark,
  ),
  themeMode: ThemeMode.system,
  home: StoryList(stories: stories),
);
bool isZawgyi(String text) {
  // Simple heuristic: Zawgyi uses certain code ranges
  final zawgyiRegex = RegExp(r'[\u1031\u103b\u107e-\u1084]');
  return zawgyiRegex.hasMatch(text);
}
String detectFont(String sample) {
  return isZawgyi(sample) ? 'Zawgyi' : 'Pyidaungsu';
}
return MaterialApp(
  theme: ThemeData(
    fontFamily: detectFont("မြန်မာစာ"), // sample text
    brightness: Brightness.light,
  ),
  darkTheme: ThemeData(
    fontFamily: detectFont("မြန်မာစာ"),
    brightness: Brightness.dark,
  ),
  themeMode: ThemeMode.system,
  home: StoryList(stories: stories),
);
class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _fontSize = 18;
  bool _darkMode = false;
  String _fontFamily = 'Pyidaungsu';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Settings")),
      body: ListView(
        children: [
          ListTile(
            title: Text("Font Size"),
            subtitle: Slider(
              min: 14,
              max: 30,
              value: _fontSize,
              onChanged: (newSize) {
                setState(() {
                  _fontSize = newSize;
                });
              },
            ),
          ),
          SwitchListTile(
            title: Text("Dark Mode"),
            value: _darkMode,
            onChanged: (val) {
              setState(() {
                _darkMode = val;
              });
            },
          ),
          DropdownButton<String>(
            value: _fontFamily,
            items: ['Pyidaungsu', 'Zawgyi'].map((font) {
              return DropdownMenuItem(
                value: font,
                child: Text(font),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _fontFamily = val!;
              });
            },
          ),
        ],
      ),
    );
  }
}
TabBar(
  tabs: [
    Tab(text: "ပုံပြင်"),
    Tab(text: "စာပေ"),
  ],
)
showSearch(
  context: context,
  delegate: StorySearch(stories),
);
IconButton(
  icon: Icon(Icons.bookmark),
  onPressed: () async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("bookmark_${story['id']}", true);
  },
)
InkWell(
  child: Text("Read more", style: TextStyle(color: Colors.blue)),
  onTap: () async {
    final url = story['link'];
    if (await canLaunch(url)) {
      await launch(url);
    }
  },
)
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewScreen extends StatelessWidget {
  final String url;
  WebViewScreen({required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Wikisource")),
      body: WebView(
        initialUrl: url,
        javascriptMode: JavascriptMode.unrestricted,
      ),
    );
  }
}
ElevatedButton(
  child: Text("Read Original"),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WebViewScreen(url: story['link']),
      ),
    );
  },
)
class StorySearch extends SearchDelegate {
  final List stories;
  StorySearch(this.stories);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = "";
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = stories.where((story) =>
      story['title'].toLowerCase().contains(query.toLowerCase()) ||
      story['content'].toLowerCase().contains(query.toLowerCase())
    ).toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final story = results[index];
        return ListTile(
          title: Text(story['title']),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StoryDetail(story: story),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = stories.where((story) =>
      story['title'].toLowerCase().contains(query.toLowerCase())
    ).toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final story = suggestions[index];
        return ListTile(
          title: Text(story['title']),
          onTap: () {
            query = story['title'];
            showResults(context);
          },
        );
      },
    );
  }
}
IconButton(
  icon: Icon(Icons.search),
  onPressed: () {
    showSearch(
      context: context,
      delegate: StorySearch(stories),
    );
  },
)
IconButton(
  icon: Icon(Icons.bookmark),
  onPressed: () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("bookmark_${widget.story['id']}", true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Bookmarked!")),
    );
  },
)
class BookmarksScreen extends StatelessWidget {
  final List stories;
  BookmarksScreen({required this.stories});

  Future<List> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    return stories.where((story) =>
      prefs.getBool("bookmark_${story['id']}") ?? false
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List>(
      future: _loadBookmarks(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return CircularProgressIndicator();
        final bookmarks = snapshot.data!;
        return ListView.builder(
          itemCount: bookmarks.length,
          itemBuilder: (context, index) {
            final story = bookmarks[index];
            return ListTile(
              title: Text(story['title']),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StoryDetail(story: story),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewScreen extends StatelessWidget {
  final String url;
  WebViewScreen({required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Wikisource")),
      body: WebView(
        initialUrl: url,
        javascriptMode: JavascriptMode.unrestricted,
      ),
    );
  }
}
ElevatedButton(
  child: Text("Read Original"),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WebViewScreen(url: story['link']),
      ),
    );
  },
)
