import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:fluttertoast/fluttertoast.dart';

class recitePage extends StatefulWidget {
  const recitePage({Key? key});

  @override
  State<recitePage> createState() => _recitePageState();
}

class _recitePageState extends State<recitePage> {
  int _counter = 0;
  late String _uid;
  late DateTime _currentDate;
  int _dailyCount = 0;
  bool isLoading = false;
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _currentDate = DateTime.now();
    initializeFirebase();
    _getDailyCount();
  }

  Future<void> initializeFirebase() async {
    await Firebase.initializeApp();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        _uid = user.uid;
      });
      _getCounterFromFirebase();
    }
  }

  void _getCounterFromFirebase() async {
    final counterDoc =
        await FirebaseFirestore.instance.collection('counters').doc(_uid).get();
    if (counterDoc.exists) {
      setState(() {
        _counter = (counterDoc.data()!['value'] ?? 0).toInt();
      });
    }
  }

  void _incrementCounter() async {
    if (await _checkDailyLimitReached()) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text("Daily Limit Reached. You cannot add more counters today."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _counter++;
      _dailyCount++;
    });

    await FirebaseFirestore.instance.collection('counters').doc(_uid).set({
      'value': _counter,
      'date': DateTime.now(),
    });

    await _updateSumOfCounters();
    await _updateDailyCounter(1);
  }

  Future<bool> _checkDailyLimitReached() async {
    return _dailyCount >= 10000;
  }

  void _addManual() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        TextEditingController manualController = TextEditingController();
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              elevation: 0.0,
              backgroundColor: Colors.white,
              child: Container(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text(
                      "Manual Add",
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    isLoading
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : TextFormField(
                            controller: manualController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: "Enter a number to add",
                            ),
                          ),
                    const SizedBox(height: 20.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  Navigator.of(context).pop();
                                },
                          child: const Text("Cancel"),
                        ),
                        ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () async {
                                  setState(() {
                                    isLoading = true;
                                    _getCounterFromFirebase();
                                  });

                                  int? number =
                                      int.tryParse(manualController.text);
                                  if (number != null) {
                                    try {
                                      if (_dailyCount + number > 10000) {
                                        Fluttertoast.showToast(
                                          msg:
                                              "Daily Limit Reached. You cannot add more counters today.",
                                          toastLength: Toast.LENGTH_LONG,
                                          backgroundColor: Colors.red,
                                        );
                                      } else {
                                        setState(() {
                                          _counter += number;
                                          _dailyCount += number;
                                        });

                                        await FirebaseFirestore.instance
                                            .collection('counters')
                                            .doc(_uid)
                                            .set({
                                          'value': _counter,
                                          'date': DateTime.now(),
                                        });

                                        await _updateSumOfCounters();
                                        await _updateDailyCounter(number);

                                        // ignore: use_build_context_synchronously
                                        Navigator.of(context).pop();

                                        Fluttertoast.showToast(
                                          msg:
                                              "$number counters added successfully",
                                          toastLength: Toast.LENGTH_SHORT,
                                          backgroundColor: Colors.green,
                                        );
                                      }
                                    } catch (e) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              "Failed to add counters. Error: $e"),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    } finally {
                                      setState(() {
                                        isLoading = false;
                                      });
                                    }
                                  } else {
                                    setState(() {
                                      isLoading = false;
                                    });
                                  }
                                },
                          child: const Text("Add"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _deleteManual() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        TextEditingController manualController = TextEditingController();
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              elevation: 0.0,
              backgroundColor: Colors.white,
              child: Container(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text(
                      "Manual Delete",
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    isLoading
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : TextFormField(
                            controller: manualController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: "Enter a number to delete",
                            ),
                          ),
                    const SizedBox(height: 20.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  Navigator.of(context).pop();
                                },
                          child: const Text("Cancel"),
                        ),
                        ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () async {
                                  setState(() {
                                    isLoading = true;
                                    _getCounterFromFirebase();
                                  });

                                  int? number =
                                      int.tryParse(manualController.text);
                                  if (number != null) {
                                    try {
                                      final counterDoc = await FirebaseFirestore
                                          .instance
                                          .collection('counters')
                                          .doc(_uid)
                                          .get();

                                      if (counterDoc.exists) {
                                        int currentCounter =
                                            counterDoc.data()!['value'] ?? 0;

                                        if (_counter <= currentCounter) {
                                          int newCounter = _counter - number;
                                          if (newCounter >= 0) {
                                            setState(() {
                                              _counter = newCounter;
                                            });
                                            await FirebaseFirestore.instance
                                                .collection('counters')
                                                .doc(_uid)
                                                .set({
                                              'value': _counter,
                                              'date': DateTime.now(),
                                            });
                                            await _updateSumOfCounters();
                                            // ignore: use_build_context_synchronously
                                            Navigator.of(context).pop();
                                            Fluttertoast.showToast(
                                              msg:
                                                  "$number counters deleted successfully",
                                              toastLength: Toast.LENGTH_SHORT,
                                              backgroundColor: Colors.green,
                                            );
                                          } else {
                                            Fluttertoast.showToast(
                                              msg:
                                                  "Cannot delete $number counters. You only have $_counter counters.",
                                              toastLength: Toast.LENGTH_LONG,
                                              backgroundColor: Colors.red,
                                            );
                                          }
                                        }
                                      } else {
                                        scaffoldMessengerKey.currentState
                                            ?.showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                "Counter document not found for user $_uid."),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      scaffoldMessengerKey.currentState
                                          ?.showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              "Failed to delete counters. Error: $e"),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    } finally {
                                      setState(() {
                                        isLoading = false;
                                      });
                                    }
                                  } else {
                                    setState(() {
                                      isLoading = false;
                                    });
                                  }
                                },
                          child: const Text("Delete"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _updateSumOfCounters() async {
    final countersSnapshot =
        await FirebaseFirestore.instance.collection('counters').get();

    Map<String, int> uidCounters = {};

    for (final doc in countersSnapshot.docs) {
      final uid = doc.id;
      final value = (doc.data()['value'] ?? 0) as int;
      if (uid != 'total') {
        uidCounters[uid] = value;
      }
    }

    // ignore: avoid_types_as_parameter_names
    int total = uidCounters.values.fold(0, (sum, counter) => sum + counter);

    await FirebaseFirestore.instance.collection('counters').doc('total').set({
      'value': total,
      'date': DateTime.now(),
    });
  }

  Future<void> _updateDailyCounter(int increment) async {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);

    DocumentReference dailyCounterRef = FirebaseFirestore.instance
        .collection('daily_counters')
        .doc('$_uid${today.year}-${today.month}-${today.day}');

    FirebaseFirestore.instance.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(dailyCounterRef);

      if (snapshot.exists) {
        int currentCount = snapshot['count'] as int;
        int newCount = currentCount + increment;
        transaction.update(dailyCounterRef, {'count': newCount});
      } else {
        transaction.set(dailyCounterRef, {'count': increment});
      }
    });
  }

  Future<void> _getDailyCount() async {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);

    DocumentSnapshot dailyCounterDoc = await FirebaseFirestore.instance
        .collection('daily_counters')
        .doc('$_uid${today.year}-${today.month}-${today.day}')
        .get();

    if (dailyCounterDoc.exists) {
      setState(() async {
        final counterDoc = await FirebaseFirestore.instance
            .collection('counters')
            .doc(_uid)
            .get();
        if (counterDoc.exists) {
          setState(() {
            _counter = (counterDoc.data()!['value'] as int?) ?? 0;
          });
        }
      });
    } else {
      setState(() {
        _dailyCount = 0;
      });
    }
  }

  Future<void> _refreshData() async {
    _getCounterFromFirebase();
  }

  @override
  Widget build(BuildContext context) {
    var mediaQuery = MediaQuery.of(context);

    return Scaffold(
      key: scaffoldMessengerKey,
      body: RefreshIndicator(
        onRefresh: _refreshData,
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
              Container(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height / 4.5,
                  ),
                  child: Column(
                    children: [
                      Text(
                        'I have recited $_counter times This Durood Pak:',
                        style: const TextStyle(color: Colors.white),
                      ),
                      Text(
                        '$_counter',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 40),
                      ),
                    ],
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: mediaQuery.size.height / 2.3,
                    ),
                    Center(
                      child: IconButton(
                        iconSize: mediaQuery.size.height * 0.3,
                        onPressed: _incrementCounter,
                        icon: Image.asset(
                          "assets/count.png",
                          filterQuality: FilterQuality.high,
                          color: Colors.teal,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
      floatingActionButton: PopupMenuButton<String>(
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'add',
            child: Text('Manual Add'),
          ),
          const PopupMenuItem(
            value: 'delete',
            child: Text('Manual Delete'),
          ),
        ],
        onSelected: (String value) {
          if (value == 'add') {
            _addManual();
          } else if (value == 'delete') {
            _deleteManual();
          }
        },
        child: const FloatingActionButton(
          onPressed: null,
          tooltip: 'Options',
          backgroundColor: Colors.teal,
          child: Icon(Icons.add),
        ),
      ),
    );
  }
}
