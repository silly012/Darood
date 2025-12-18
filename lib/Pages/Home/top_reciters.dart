import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class topReciters extends StatefulWidget {
  const topReciters({Key? key}) : super(key: key);

  @override
  State<topReciters> createState() => _topRecitersState();

  DateTime getStartOfWeek(DateTime now) {
    int dayOfWeek = now.weekday;
    return now.subtract(Duration(days: dayOfWeek - 1)).toUtc();
  }

  DateTime getStartOfMonth(DateTime now) {
    return DateTime(now.year, now.month, 1).toUtc();
  }
}

class _topRecitersState extends State<topReciters>
    with TickerProviderStateMixin {
  final List<String> items = ['All time', 'This week', 'This month'];
  String selectedItem = 'All time';
  int? _total;
  List<Map<String, dynamic>> _recitersData = [];
  bool _isLoading = false;
  late AnimationController _listTileController;
  late Animation<double> _listTileAnimation;

  @override
  void initState() {
    super.initState();
    _listTileController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _listTileAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _listTileController, curve: Curves.easeInOut),
    );
    _getCounterFromFirebase();
  }

  @override
  void dispose() {
    _listTileController.dispose();
    super.dispose();
  }

  void _getCounterFromFirebase({DateTime? startDate, DateTime? endDate}) async {
    final counterDoc =
        FirebaseFirestore.instance.collection('counters').doc('total');

    FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(counterDoc);
      if (snapshot.exists) {
        setState(() {
          _total = (snapshot.data()?['value'] ?? 0).toInt();
        });
        _getTopReciters(startDate: startDate, endDate: endDate);
      }
    });
  }

  void _getTopReciters({DateTime? startDate, DateTime? endDate}) async {
    setState(() {
      _isLoading = true;
    });

    // Update the query to include date filtering
    Query<Map<String, dynamic>> query = FirebaseFirestore.instance
        .collection('counters')
        .withConverter<Map<String, dynamic>>(
          fromFirestore: (snapshot, _) => snapshot.data()!,
          toFirestore: (data, _) => data,
        );

    if (startDate != null && endDate != null) {
      query = query
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate));
    }

    QuerySnapshot<Map<String, dynamic>> countersSnapshot = await query.get();

    List<Map<String, dynamic>> reciters = [];
    int total = 0;

    for (QueryDocumentSnapshot<Map<String, dynamic>> doc
        in countersSnapshot.docs) {
      if (doc.id == 'total') continue;

      String uid = doc.id;
      int value = doc.data()['value'] ?? 0;
      reciters.add({'uid': uid, 'value': value});
      total += value;
      print('Reciter ID: $uid, Value: $value');
    }

    // Sort reciters based on the value
    reciters.sort((a, b) => b['value'].compareTo(a['value']));

    _recitersData.clear();
    for (var reciter in reciters) {
      String uid = reciter['uid'];
      DocumentSnapshot<Map<String, dynamic>> userSnapshot =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();

      if (userSnapshot.exists) {
        Map<String, dynamic> userData = userSnapshot.data()!;
        _recitersData.add({
          'firstName': userData['firstName'],
          'lastName': userData['lastName'],
          'city': userData['city'],
          'country': userData['country'],
          'value': reciter['value'],
        });
      }
    }

    print('Total value calculated: $total');

    setState(() {
      _isLoading = false;
      _total = total;
    });

    _listTileController.forward(from: 0);
  }

  Future<void> _refreshData() async {
    setState(() {
      _recitersData.clear();
    });
    _getCounterFromFirebase();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: Stack(
          children: <Widget>[
            Column(
              children: [
                Container(
                  alignment: Alignment.topCenter,
                  child: Image.asset(
                    "assets/durood.jpg",
                    height: size.height / 3,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      DropdownButton<String>(
                        value: selectedItem,
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              selectedItem = newValue;
                            });

                            DateTime now = DateTime.now().toUtc();
                            DateTime startDate;
                            DateTime endDate = now;

                            switch (newValue) {
                              case 'This week':
                                startDate = widget.getStartOfWeek(now);
                                break;
                              case 'This month':
                                startDate = widget.getStartOfMonth(now);
                                break;
                              default:
                                startDate =
                                    DateTime.fromMillisecondsSinceEpoch(0)
                                        .toUtc();
                                endDate = DateTime.now().toUtc();
                                break;
                            }

                            _getTopReciters(
                                startDate: startDate, endDate: endDate);
                          }
                        },
                        items: items.map<DropdownMenuItem<String>>(
                          (String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          },
                        ).toList(),
                      )
                    ],
                  ),
                ),
                _isLoading
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: size.height / 4,
                          ),
                          child: const CircularProgressIndicator(),
                        ),
                      )
                    : Expanded(
                        child: FadeTransition(
                          opacity: _listTileAnimation,
                          child: ListView.builder(
                            itemCount: _recitersData.length,
                            itemBuilder: (context, index) {
                              var reciter = _recitersData[index];
                              Color? tileColor = index % 2 == 0
                                  ? Colors.white30
                                  : Colors.grey[200];
                              return SizeTransition(
                                sizeFactor: _listTileAnimation,
                                child: Container(
                                  color: tileColor,
                                  child: ListTile(
                                    title: Text(
                                      '${index + 1}. ${reciter['firstName']} ${reciter['lastName']}',
                                    ),
                                    subtitle: Text(
                                      '${reciter['city']}, ${reciter['country']}',
                                    ),
                                    trailing: Text(
                                      '${reciter['value'] ?? '0'}',
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
              ],
            ),
            Positioned(
              top: size.height / 4.5,
              left: 0,
              right: 0,
              child: Container(
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    if (_total != null)
                      Text(
                        'We have recited $_total times This Durood Pak:',
                        style: const TextStyle(color: Colors.white),
                      ),
                    if (_total != null)
                      Text(
                        '$_total',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 40),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
