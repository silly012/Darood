import 'dart:async';
import 'package:dailyduroodshareef/Pages/Events/daily_ayat.dart';
import 'package:dailyduroodshareef/Pages/Events/daily_friday.dart';
import 'package:dailyduroodshareef/Pages/Events/daily_hadees.dart';
import 'package:dailyduroodshareef/Pages/Events/daily_quote.dart';
import 'package:flutter/material.dart';

class SliderWidget extends StatefulWidget {
  const SliderWidget({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SliderWidgetState createState() => _SliderWidgetState();
}

class _SliderWidgetState extends State<SliderWidget> {
  int _currentPageIndex = 0;

  final PageController _pageController = PageController();

  late Timer _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      if (_currentPageIndex < 2) {
        _currentPageIndex++;
      } else {
        _currentPageIndex = 0;
      }

      _pageController.animateToPage(
        _currentPageIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height / 1.8,
            child: PageView(
              controller: _pageController,
              onPageChanged: (int index) {
                setState(() {
                  _currentPageIndex = index;
                });
              },
              children: [
                const DailyAyatWidget(),
                const DailyHadeesWidget(),
                if (DateTime.now().weekday == DateTime.friday)
                  const DailyFridayWidget(),
                if (DateTime.now().weekday != DateTime.friday)
                  const DailyQuoteWidget(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
