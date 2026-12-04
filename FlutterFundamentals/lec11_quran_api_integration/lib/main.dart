
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

// MAIN APP

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// SPLASH SCREEN

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    // TODO: implement initState

    Timer(
      Duration(seconds: 3),
      () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => SurahScreen()),
        );
      },
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          height: double.infinity,
          width: double.infinity,
          child: Image.asset("assets/images/quran.png"),
        ),
      ),
      backgroundColor: Colors.brown[900],
    );
  }
}


// FETCH ALL SURAHS FROM API
Future<List<dynamic>> fetchSurahs() async {

  final response = await http.get(
    Uri.parse("https://api.alquran.cloud/v1/surah"),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data["data"];
  } else {
    throw Exception("Failed to load Surahs");
  }
}

// HOME SCREEN

class SurahScreen extends StatefulWidget {
  const SurahScreen({super.key});

  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends State<SurahScreen> {

  late Future<List<dynamic>> surahs;

  @override
  void initState() {
    super.initState();
    surahs = fetchSurahs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Al-Quran"),
        backgroundColor: Colors.green.shade900,
        foregroundColor: Colors.white,
      ),

      body: FutureBuilder<List<dynamic>>(
        future: surahs,

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text("Something went wrong!"),
            );
          }

          final surahList = snapshot.data!;

          return ListView.builder(
            itemCount: surahList.length,

            itemBuilder: (context, index) {

              final surah = surahList[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),

                child: ListTile(
                  leading: CircleAvatar(
                    child: Text("${surah["number"]}"),
                  ),

                  title: Text(
                    surah["englishName"],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: Text(
                    "${surah["englishNameTranslation"]} | "
                    "${surah["numberOfAyahs"]} Ayahs",
                  ),

                  trailing: Text(
                    surah["name"],
                    style: GoogleFonts.amiri(fontSize: 22),
                  ),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SurahDetail(
                          surahNumber: surah["number"],
                          surahName: surah["englishName"],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// FETCH SELECTED SURAH

Future<Map<String, dynamic>> fetchAyahs(int number) async {

  final response = await http.get(
    Uri.parse("https://api.alquran.cloud/v1/surah/$number"),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data["data"];
  } else {
    throw Exception("Failed to load Surah");
  }
}

// SURAH DETAIL SCREEN

class SurahDetail extends StatefulWidget {

  final int surahNumber;
  final String surahName;

  const SurahDetail({
    super.key,
    required this.surahNumber,
    required this.surahName,
  });

  @override
  State<SurahDetail> createState() => _SurahDetailState();
}

class _SurahDetailState extends State<SurahDetail> {

  late Future<Map<String, dynamic>> surah;

  @override
  void initState() {
    super.initState();
    surah = fetchAyahs(widget.surahNumber);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.surahName),
        backgroundColor: Colors.green.shade900,
        foregroundColor: Colors.white,
      ),

      body: FutureBuilder<Map<String, dynamic>>(
        future: surah,

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text("Unable to load Surah"),
            );
          }

          final ayahs = snapshot.data!["ayahs"];

          return ListView.builder(
            itemCount: ayahs.length,

            itemBuilder: (context, index) {

              final ayah = ayahs[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [

                      Text(
                        ayah["text"],
                        textAlign: TextAlign.right,
                        style: GoogleFonts.amiri(
                          fontSize: 27,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: CircleAvatar(
                          radius: 16,
                          child: Text(
                            "${ayah["numberInSurah"]}",
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
