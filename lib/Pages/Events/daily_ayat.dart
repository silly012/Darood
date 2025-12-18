// ignore_for_file: library_private_types_in_public_api, sort_child_properties_last

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import 'package:share/share.dart';
import 'package:cached_network_image/cached_network_image.dart';

class RandomPhoto extends StatelessWidget {
  final Future<FirebaseApp> _initialization = Firebase.initializeApp();

  RandomPhoto({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return const DailyAyatWidget();
        }
        return const CircularProgressIndicator();
      },
    );
  }
}

class DailyAyatWidget extends StatefulWidget {
  const DailyAyatWidget({super.key});

  @override
  _DailyAyatWidgetState createState() => _DailyAyatWidgetState();
}

class _DailyAyatWidgetState extends State<DailyAyatWidget> {
  String dailyPhotoUrl = '';
  final DailyPhotoService photoService = DailyPhotoService();

  @override
  void initState() {
    super.initState();
    _loadDailyPhoto();
  }

  Future<void> _loadDailyPhoto() async {
    String url = await photoService.getDailyPhotoUrl();
    setState(() {
      dailyPhotoUrl = url;
    });
  }

  Future<void> _sharePhoto() async {
    if (dailyPhotoUrl.isEmpty) return;

    final http.Response response = await http.get(Uri.parse(dailyPhotoUrl));
    final Uint8List bytes = response.bodyBytes;

    final Directory tempDir = await getTemporaryDirectory();
    final String path = '${tempDir.path}/daily_ayat.jpg';
    final File imageFile = File(path);
    await imageFile.writeAsBytes(bytes);

    await Share.shareFiles([path], text: "Check out today's Ayat!");
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      height: size.height / 2.05,
      width: size.width / 1.05,
      child: dailyPhotoUrl.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Ayat Of The Day',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () async {
                          await _sharePhoto();
                        },
                        icon: const Icon(
                          Icons.share,
                          color: Colors.white,
                        ),
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(
                              left: 8, right: 8, bottom: 4),
                          child: CachedNetworkImage(
                            imageUrl: dailyPhotoUrl,
                            placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator()),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error_outline),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      decoration: BoxDecoration(
        color: Colors.teal,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 7,
            offset: const Offset(0, 6),
          ),
        ],
      ),
    );
  }
}

class DailyPhotoService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> getDailyPhotoUrl() async {
    String today = DateTime.now().toString().substring(0, 10);

    var snapshot = await _firestore.collection('daily_ayat').doc(today).get();
    if (snapshot.exists) {
      return snapshot.data()!['photoUrl'];
    } else {
      String photoUrl = await _selectRandomPhoto();

      await _firestore.collection('daily_ayat').doc(today).set({
        'photoUrl': photoUrl,
      });

      return photoUrl;
    }
  }

  Future<String> _selectRandomPhoto() async {
    var listResult = await _storage.ref().child('daily_Ayat').listAll();
    var items = listResult.items;

    var randomIndex = Random().nextInt(items.length);
    var randomItem = items[randomIndex];
    return randomItem.getDownloadURL();
  }
}
