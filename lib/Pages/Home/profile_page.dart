import 'package:dailyduroodshareef/Pages/Home/nav_bar.dart';
import 'package:dailyduroodshareef/Pages/Home/profile_edit.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? _firstName, _lastName, _gender, _country, _state, _city, _fullAddress;
  File? _imageFile;
  bool isLoading = false;

  Future<void> _fetchUserData() async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    setState(() {
      isLoading = true;
    });

    if (uid != null) {
      DocumentSnapshot userData =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      Map<String, dynamic>? data = userData.data() as Map<String, dynamic>?;

      if (data != null) {
        setState(() {
          _firstName = data['firstName'];
          _lastName = data['lastName'];
          _gender = data['gender'];
          _country = data['country'];
          _state = data['state'];
          _city = data['city'];
          _fullAddress = data['fullAddress'];
        });

        if (userData['profilePhotoURL'] != null) {
          firebase_storage.Reference ref = firebase_storage
              .FirebaseStorage.instance
              .ref()
              .child('profile_photos')
              .child('$uid.jpg');
          _downloadProfilePhoto(ref);
        }
      }
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _downloadProfilePhoto(firebase_storage.Reference ref) async {
    try {
      final url = await ref.getDownloadURL();
      final imageFile = File(await _urlToFile(url));
      setState(() {
        _imageFile = imageFile;
      });
    } catch (e) {
      print('Failed to load profile photo: $e');
    }
  }

  Future<String> _urlToFile(String imageUrl) async {
    final response = await http.get(Uri.parse(imageUrl));
    final documentDirectory = await getApplicationDocumentsDirectory();
    final file = File('${documentDirectory.path}/temp.jpg');

    file.writeAsBytesSync(response.bodyBytes);
    return file.path;
  }

  @override
  void initState() {
    super.initState();

    _fetchUserData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Colors.white,
          onPressed: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => navbar()),
            );
          },
        ),
        title: const Text(
          'My Profile',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.teal,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.teal,
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_imageFile != null)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Container(
                        // ignore: sort_child_properties_last
                        child: CircleAvatar(
                          radius: 60,
                          backgroundImage: FileImage(_imageFile!),
                        ),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 3,
                              blurRadius: 7,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Container(
                        // ignore: sort_child_properties_last
                        child: const CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: 60,
                            child: Icon(
                              Icons.person_2_outlined,
                              color: Colors.grey,
                              size: 60,
                            )),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 3,
                              blurRadius: 7,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDataRow('First Name', _firstName),
                        const Divider(),
                        _buildDataRow('Last Name', _lastName),
                        const Divider(),
                        _buildDataRow('Gender', _gender),
                        const Divider(),
                        _buildDataRow('Country', _country),
                        const Divider(),
                        _buildDataRow('State', _state),
                        const Divider(),
                        _buildDataRow('City', _city),
                        const Divider(),
                        _buildDataRow('Full Address', _fullAddress),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => profileEdit()),
                                );
                              },
                              child: const Text(
                                'Edit Profile',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDataRow(String label, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label:',
          style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600]),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                value ?? '',
                style: const TextStyle(fontSize: 16.0),
              ),
            ),
            // IconButton(
            //   icon: Icon(
            //     Icons.edit,
            //     color: Colors.grey[600],
            //   ),
            //   onPressed: () {
            //     _editField(label, value);
            //   },
            // ),
          ],
        ),
      ],
    );
  }

  // ignore: unused_element
  void _editField(String label, String? value) {
    showDialog(
      context: context,
      builder: (context) {
        TextEditingController controller = TextEditingController(text: value);
        return AlertDialog(
            title: Text('Edit $label'),
            content: label == 'Gender'
                ? DropdownButtonFormField<String>(
                    value: value,
                    items: ['Male', 'Female', 'Other'].map((String gender) {
                      return DropdownMenuItem<String>(
                        value: gender,
                        child: Text(gender),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      controller.text = newValue!;
                    },
                  )
                : AlertDialog(
                    title: Text('Edit $label'),
                    content: TextFormField(
                      controller: controller,
                      decoration: InputDecoration(
                        hintText: 'Enter $label',
                      ),
                    ),
                    actions: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          _updateData(label, controller.text);
                          Navigator.pop(context);
                        },
                        child: const Text('Save'),
                      ),
                    ],
                  ));
      },
    );
  }

  void _updateData(String label, String newValue) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid != null) {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        label.toLowerCase(): newValue,
      });

      setState(() {
        switch (label) {
          case 'First Name':
            _firstName = newValue;
            break;
          case 'Last Name':
            _lastName = newValue;
            break;
          case 'Gender':
            _gender = newValue;
            break;
          case 'Country':
            _country = newValue;
            break;
          case 'State':
            _state = newValue;
            break;
          case 'City':
            _city = newValue;
            break;
          case 'Full Address':
            _fullAddress = newValue;
            break;
        }
      });
    }
  }

  // ignore: unused_element
  Future<void> _pickImage() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      setState(() {
        _imageFile = File(pickedImage.path);
      });
    }
  }
}
