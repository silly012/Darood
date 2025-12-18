import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dailyduroodshareef/Pages/Events/daily_hadees.dart';
import 'package:dailyduroodshareef/Pages/Events/daily_quote.dart';
import 'package:dailyduroodshareef/Pages/Events/daily_ayat.dart';
import 'package:dailyduroodshareef/Pages/Events/daily_friday.dart';
import 'package:flutter/material.dart';
import 'my_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int? _total;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // _requestPermissions();
    _getCounterFromFirebase();
  }

  get searchController => null;

  // Future<void> _requestPermissions() async {
  //   bool allPermissionsGranted =
  //       await PermissionHandler.requestCameraAndStoragePermissions();
  //   print("Permissions granted: $allPermissionsGranted");

  //   if (!allPermissionsGranted) {}
  // }

  Future<void> _refreshData() async {
    _getCounterFromFirebase();
  }

  void _getCounterFromFirebase() async {
    final counterDoc =
        FirebaseFirestore.instance.collection('counters').doc('total');

    FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(counterDoc);
      if (snapshot.exists) {
        setState(() {
          _total = (snapshot.data()!['value'] ?? 0).toInt();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var mediaQuery = MediaQuery.of(context);

    return Scaffold(
      key: _scaffoldKey,
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Stack(
              children: <Widget>[
                Container(
                  alignment: Alignment.topCenter,
                  child: Image.asset(
                    "assets/durood.jpg",
                    height: mediaQuery.size.height / 3,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height / 25,
                  ),
                  child: IconButton(
                      icon: const Icon(
                        Icons.menu,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        _scaffoldKey.currentState?.openDrawer();
                      }),
                ),
                Container(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: MediaQuery.of(context).size.height / 4.5,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'We have recited $_total times This Durood Pak:',
                            style: const TextStyle(color: Colors.white),
                          ),
                          Text(
                            '$_total',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 40),
                          ),
                          SizedBox(
                            height: mediaQuery.size.height / 25,
                          ),
                          // SliderWidget(),

                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              DailyAyatWidget(),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              DailyHadeesWidget(),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),

                          if (DateTime.now().weekday == DateTime.friday)
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                DailyFridayWidget(),
                              ],
                            ),

                          if (DateTime.now().weekday != DateTime.friday)
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                DailyQuoteWidget(),
                              ],
                            ),
                          const SizedBox(
                            height: 10,
                          ),
                          const SingleChildScrollView(
                            padding: EdgeInsets.only(left: 5, right: 5),
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                // PhotoWidget(),
                              ],
                            ),
                          ),
                          // SizedBox(
                          //   height: 10,
                          // )
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ),
      ),
      drawer: const myDrawer(),
    );
  }
}
