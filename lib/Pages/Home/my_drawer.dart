import 'package:dailyduroodshareef/Pages/Home/home_page.dart';
import 'package:dailyduroodshareef/Pages/Home/profile_edit.dart';
import 'package:dailyduroodshareef/Pages/Home/profile_page.dart';
import 'package:dailyduroodshareef/Pages/Login/login_page.dart';

import 'package:dailyduroodshareef/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

class myDrawer extends StatefulWidget {
  const myDrawer({Key? key}) : super(key: key);

  @override
  _MyDrawerState createState() => _MyDrawerState();
}

class _MyDrawerState extends State<myDrawer> {
  late Future<DocumentSnapshot> _userDataFuture;

  @override
  void initState() {
    super.initState();
    _userDataFuture = _fetchUserData();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FutureBuilder<DocumentSnapshot>(
              future: _userDataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildHeader(
                    name: 'Loading...',
                    email: FirebaseAuth.instance.currentUser?.email ??
                        'email@example.com',
                    profilePhotoURL: null,
                  );
                } else {
                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  } else {
                    if (snapshot.data == null ||
                        snapshot.data!.data() == null) {
                      return _buildHeader(
                        name: 'Tap to add',
                        email: FirebaseAuth.instance.currentUser?.email ??
                            'email@example.com',
                        profilePhotoURL: null,
                      );
                    }
                    final userData =
                        snapshot.data!.data() as Map<String, dynamic>;

                    final String firstName = userData['firstName'] ?? 'Name';
                    final String lastName = userData['lastName'] ?? '';
                    final String email =
                        FirebaseAuth.instance.currentUser?.email ??
                            'email@example.com';
                    final String? profilePhotoURL = userData['profilePhotoURL'];

                    return _buildHeader(
                      name: '$firstName $lastName',
                      email: email,
                      profilePhotoURL: profilePhotoURL,
                    );
                  }
                }
              },
            ),
            Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.home_outlined),
                  title: const Text('Home'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HomePage()),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.account_circle_outlined),
                  title: const Text('Profile'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProfilePage()),
                    );
                  },
                ),
                const Divider(
                  color: Colors.black45,
                ),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Settings'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SettingsPage()),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text("Logout"),
                          content:
                              const Text("Are you sure you want to logout?"),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () async {
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (BuildContext context) {
                                    return const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.teal,
                                      ),
                                    );
                                  },
                                );

                                try {
                                  await FirebaseAuth.instance.signOut();

                                  Navigator.of(context)
                                      .pushReplacement(MaterialPageRoute(
                                    builder: (context) => loginPage(),
                                  ));
                                } catch (e) {
                                  Navigator.of(context).pop();
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: const Text("Error"),
                                        content: const Text(
                                            "Something went wrong. Please try again later."),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                            },
                                            child: const Text("OK"),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                }
                              },
                              child: const Text("Logout"),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
      {required String name, required String email, String? profilePhotoURL}) {
    return Material(
      color: Colors.teal,
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => profileEdit()),
          );
        },
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            bottom: 24,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 52,
                  backgroundImage: profilePhotoURL != null
                      ? CachedNetworkImageProvider(profilePhotoURL)
                          as ImageProvider
                      : null,
                  child: profilePhotoURL == null
                      ? Icon(Icons.person, size: 60, color: Colors.grey[400])
                      : null,
                ),
              ),
              const SizedBox(
                height: 12,
              ),
              Text(
                name,
                style: const TextStyle(fontSize: 28, color: Colors.white),
              ),
              Text(
                email,
                style: const TextStyle(fontSize: 14, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<DocumentSnapshot> _fetchUserData() async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    return await FirebaseFirestore.instance.collection('users').doc(uid).get();
  }
}
