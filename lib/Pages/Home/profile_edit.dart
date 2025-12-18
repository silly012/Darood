import 'package:csc_picker/csc_picker.dart';
import 'package:dailyduroodshareef/services/permissions/permission.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class profileEdit extends StatefulWidget {
  @override
  _profileEditState createState() => _profileEditState();
}

class _profileEditState extends State<profileEdit> {
  String _selectedGender = 'Male';
  String? _selectedCountry, _selectedState, _selectedCity;
  String? _firstName, _lastName, _fullAddress;
  File? _imageFile;
  bool isLoading = false;

  Future<bool> _requestPermission() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.storage,
    ].request();

    return statuses[Permission.camera] == PermissionStatus.granted &&
        statuses[Permission.storage] == PermissionStatus.granted;
  }

  Future<void> _pickImage() async {
    bool permissionGranted =
        await PermissionHandler.requestCameraAndStoragePermissions();
    if (permissionGranted) {
      // ignore: use_build_context_synchronously
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Select Image Source"),
            content: SingleChildScrollView(
              child: ListBody(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      GestureDetector(
                        child: Column(
                          children: [
                            Icon(
                              Icons.add_a_photo,
                              size: 50,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(height: 10),
                            const Text("Camera"),
                          ],
                        ),
                        onTap: () async {
                          Navigator.of(context).pop();
                          final pickedImage = await ImagePicker().pickImage(
                            source: ImageSource.camera,
                          );
                          if (pickedImage != null) {
                            setState(() {
                              _imageFile = File(pickedImage.path);
                            });
                          }
                        },
                      ),
                      GestureDetector(
                        child: Column(
                          children: [
                            Icon(
                              Icons.photo_library,
                              size: 50,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(height: 10),
                            const Text("Gallery"),
                          ],
                        ),
                        onTap: () async {
                          Navigator.of(context).pop();
                          final pickedImage = await ImagePicker()
                              .pickImage(source: ImageSource.gallery);
                          if (pickedImage != null) {
                            setState(() {
                              _imageFile = File(pickedImage.path);
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      // ignore: use_build_context_synchronously
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Permission Required"),
            content: const Text(
                "Permission to access camera and storage is required to proceed."),
            actions: <Widget>[
              TextButton(
                child: const Text("Cancel"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              TextButton(
                child: const Text("Permissions"),
                onPressed: () {
                  Navigator.of(context).pop();
                  openAppSettings();
                },
              ),
            ],
          );
        },
      );
    }
  }

  Future<void> _fetchUserData() async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    setState(() {
      isLoading = true;
    });

    if (uid != null) {
      DocumentSnapshot userData =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();

      if (userData.exists) {
        setState(() {
          _firstName = userData['firstName'];
          _lastName = userData['lastName'];
          _selectedGender = userData['gender'];
          _selectedCountry = userData['country'];
          _selectedState = userData['state'];
          _selectedCity = userData['city'];
          _fullAddress = userData['fullAddress'];
        });

        if (userData['profilePhotoURL'] != null) {
          firebase_storage.Reference ref = firebase_storage
              .FirebaseStorage.instance
              .ref()
              .child('profile_photos')
              .child('$uid.jpg');
          try {
            final url = await ref.getDownloadURL();
            final imageFile = File(await _urlToFile(url));
            setState(() {
              _imageFile = imageFile;
            });
          } catch (e) {
            print('Failed to load profile photo: $e');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to load profile photo'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        setState(() {
          _firstName = null;
          _lastName = null;
          _selectedGender = 'Male';
          _selectedCountry = null;
          _selectedState = null;
          _selectedCity = null;
          _fullAddress = null;
        });
      }
    }

    setState(() {
      isLoading = false;
    });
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

  void _saveProfile() async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid != null) {
      setState(() {
        isLoading = true;
      });

      String? photoURL;
      if (_imageFile != null) {
        firebase_storage.Reference ref = firebase_storage
            .FirebaseStorage.instance
            .ref()
            .child('profile_photos')
            .child('$uid.jpg');
        await ref.putFile(_imageFile!);
        photoURL = await ref.getDownloadURL();
      }

      DocumentReference userDocRef =
          FirebaseFirestore.instance.collection('users').doc(uid);

      await userDocRef.set({
        'firstName': _firstName,
        'lastName': _lastName,
        'gender': _selectedGender,
        'country': _selectedCountry,
        'state': _selectedState,
        'city': _selectedCity,
        'fullAddress': _fullAddress,
        'profilePhotoURL': photoURL,
      });

      setState(() {
        isLoading = false;
      });

      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save profile'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Colors.white,
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        backgroundColor: Colors.teal,
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.teal,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (_imageFile != null)
                          CircleAvatar(
                            radius: 60,
                            backgroundImage: FileImage(_imageFile!),
                          )
                        else
                          const CircleAvatar(
                              backgroundColor: Colors.teal,
                              radius: 60,
                              child: Icon(
                                Icons.add_a_photo_outlined,
                                size: 60,
                                color: Colors.white,
                              )),
                        if (_imageFile != null)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                              child: const Icon(
                                Icons.add_a_photo,
                                color: Colors.teal,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey),
                    ),
                    child: TextFormField(
                      onChanged: (value) {
                        _firstName = value;
                      },
                      initialValue: _firstName ?? '',
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 15.0),
                        hintText: 'First Name',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey),
                    ),
                    child: TextFormField(
                      onChanged: (value) {
                        _lastName = value;
                      },
                      initialValue: _lastName ?? '',
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 15.0),
                        hintText: 'Last Name',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: _selectedGender,
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedGender = newValue!;
                        });
                      },
                      items: <String>['Male', 'Female', 'Other']
                          .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 15.0),
                        hintText: 'Select Gender',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  CSCPicker(
                    layout: Layout.vertical,
                    flagState: CountryFlag.ENABLE,
                    onCountryChanged: (country) {
                      setState(() {
                        _selectedCountry = country;
                      });
                    },
                    onStateChanged: (state) {
                      setState(() {
                        _selectedState = state;
                      });
                    },
                    onCityChanged: (city) {
                      setState(() {
                        _selectedCity = city;
                      });
                    },
                    countrySearchPlaceholder: "Country",
                    stateSearchPlaceholder: "State",
                    citySearchPlaceholder: "City",
                    countryDropdownLabel: "Select Country",
                    stateDropdownLabel: "Select State",
                    cityDropdownLabel: "Select City",
                    dropdownDialogRadius: 12.0,
                    searchBarRadius: 30.0,
                    currentCountry: _selectedCountry,
                    currentCity: _selectedCity,
                    currentState: _selectedState,
                    dropdownDecoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(10)),
                        color: const Color.fromARGB(255, 236, 236, 236),
                        border: Border.all(
                          color: Colors.grey,
                        )),
                    disabledDropdownDecoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(10)),
                        color: const Color.fromARGB(255, 236, 236, 236),
                        border: Border.all(
                          color: Colors.grey,
                        )),
                    selectedItemStyle: const TextStyle(
                        fontSize: 16, color: Color.fromARGB(255, 95, 95, 95)),
                    dropdownHeadingStyle: TextStyle(
                        color: Colors.grey.shade900,
                        fontSize: 17,
                        fontWeight: FontWeight.bold),
                    dropdownItemStyle: TextStyle(
                      color: Colors.grey.shade800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey),
                    ),
                    child: TextFormField(
                      onChanged: (value) {
                        _fullAddress = value;
                      },
                      initialValue: _fullAddress ?? '',
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 15.0),
                        hintText: 'Full Address',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                    onPressed: isLoading
                        ? null
                        : () {
                            if (_firstName == null ||
                                _lastName == null ||
                                _selectedCountry == null ||
                                _selectedState == null ||
                                _selectedCity == null ||
                                _fullAddress == null ||
                                _firstName!.isEmpty ||
                                _lastName!.isEmpty ||
                                _selectedCountry!.isEmpty ||
                                _selectedState!.isEmpty ||
                                _selectedCity!.isEmpty ||
                                _fullAddress!.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('All fields are required'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            } else {
                              _saveProfile();
                            }
                          },
                    child: Text(
                      isLoading ? 'Saving...' : 'Save',
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
