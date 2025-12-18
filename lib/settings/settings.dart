import 'package:dailyduroodshareef/Pages/Home/profile_edit.dart';
import 'package:dailyduroodshareef/Pages/notifications.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          'Settings',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person_2_outlined),
            title: const Text('Personal Details'),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => profileEdit()));
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notifications'),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => notificationPage()));
            },
          ),
        ],
      ),
    );
  }
}
