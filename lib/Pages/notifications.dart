import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class notificationPage extends StatefulWidget {
  @override
  _notificationPageState createState() => _notificationPageState();
}

class _notificationPageState extends State<notificationPage> {
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _dailyWidgetNotification = true;
  bool _dailyFridayNotification = true;
  bool _specificDayNotification = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          "Notification Settings",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: ListView(
        children: [
          _buildNotificationListTile(
            "Daily Widgets",
            "Daily Ayat, Hadees and Quotes Notifications",
            _dailyWidgetNotification,
            (value) {
              setState(() {
                _dailyWidgetNotification = value;
              });
            },
          ),
          _buildNotificationListTile(
            "Friday Notifications",
            "Friday Special Widget Notifications",
            _dailyFridayNotification,
            (value) {
              setState(() {
                _dailyFridayNotification = value;
              });
            },
          ),
          _buildNotificationListTile(
            "Specific Day Notifications",
            "Specific days like Eid day",
            _specificDayNotification,
            (value) {
              setState(() {
                _specificDayNotification = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationListTile(
      String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        activeColor: Colors.teal,
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
