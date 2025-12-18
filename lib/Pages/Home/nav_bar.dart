import 'package:dailyduroodshareef/Pages/Home/home_page.dart';
import 'package:flutter/material.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:dailyduroodshareef/Pages/Home/profile_page.dart';
import 'package:dailyduroodshareef/Pages/Home/recite_page.dart';
import 'package:dailyduroodshareef/Pages/Home/top_reciters.dart';

class navbar extends StatefulWidget {
  static const title = 'salomon_bottom_bar';

  @override
  _navbarState createState() => _navbarState();
}

class _navbarState extends State<navbar> {
  var _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: navbar.title,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: Scaffold(
        bottomNavigationBar: SalomonBottomBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: [
            SalomonBottomBarItem(
              icon: _currentIndex == 0
                  ? const Icon(
                      Icons.home,
                    )
                  : const Icon(
                      Icons.home_outlined,
                      color: Colors.grey,
                    ),
              title: const Text("Home"),
              selectedColor: Colors.purple,
            ),
            SalomonBottomBarItem(
              icon: _currentIndex == 1
                  ? const Icon(
                      Icons.book_online,
                    )
                  : const Icon(
                      Icons.book_online_outlined,
                      color: Colors.grey,
                    ),
              title: const Text("Recite"),
              selectedColor: Colors.pink,
            ),
            SalomonBottomBarItem(
              icon: _currentIndex == 2
                  ? const Icon(
                      Icons.abc,
                    )
                  : const Icon(
                      Icons.abc_outlined,
                      color: Colors.grey,
                    ),
              title: const Text("Top Reciters"),
              selectedColor: Colors.orange,
            ),
            SalomonBottomBarItem(
              icon: _currentIndex == 3
                  ? const Icon(
                      Icons.person_2,
                    )
                  : const Icon(
                      Icons.person_2_outlined,
                      color: Colors.grey,
                    ),
              title: const Text("Profile"),
              selectedColor: Colors.teal,
            ),
          ],
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: [
            const HomePage(),
            const recitePage(),
            const topReciters(),
            ProfilePage(),
          ],
        ),
      ),
    );
  }
}
