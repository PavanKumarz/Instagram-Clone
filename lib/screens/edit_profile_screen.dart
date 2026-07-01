import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:instagram_clone/colors.dart';
import 'package:instagram_clone/widgets/my_button.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController bioController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

  String? photoUrl;
  File? _selectedImage;
  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> pickProfileImage() async {
    final permission = await PhotoManager.requestPermissionExtend();

    if (!permission.hasAccess) return;

    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      onlyAll: true,
    );

    if (albums.isEmpty) return;

    final images = await albums.first.getAssetListPaged(page: 0, size: 200);

    if (images.isEmpty) return;

    final asset = await showModalBottomSheet<AssetEntity>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return SizedBox(
          height: 500,
          child: GridView.builder(
            itemCount: images.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
            ),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  Navigator.pop(context, images[index]);
                },
                child: Image(
                  image: AssetEntityImageProvider(
                    images[index],
                    isOriginal: false,
                  ),
                  fit: BoxFit.cover,
                ),
              );
            },
          ),
        );
      },
    );

    if (asset == null) return;

    final file = await asset.file;

    if (file == null) return;

    setState(() {
      _selectedImage = file;
    });
  }

  Future<void> loadUserData() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      final data = doc.data();

      if (data != null) {
        usernameController.text = data["username"] ?? "";
        bioController.text = data["bio"] ?? "";
        photoUrl = data["photoUrl"];
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> saveProfile() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      String? newPhotoUrl = photoUrl;

      if (_selectedImage != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child("profilePictures")
            .child("$uid.jpg");
        await ref.putFile(_selectedImage!);

        newPhotoUrl = await ref.getDownloadURL();
      }

      await FirebaseFirestore.instance.collection("users").doc(uid).update({
        "username": usernameController.text.trim(),
        "bio": bioController.text.trim(),
        "photoUrl": newPhotoUrl,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: mobileBackgroundColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickProfileImage,
              child: CircleAvatar(
                radius: 40,
                backgroundImage: _selectedImage != null
                    ? FileImage(_selectedImage!)
                    : (photoUrl != null && photoUrl!.isNotEmpty
                          ? NetworkImage(photoUrl!)
                          : null),
                child:
                    (_selectedImage == null &&
                        (photoUrl == null || photoUrl!.isEmpty))
                    ? const Icon(Icons.person, size: 40)
                    : null,
              ),
            ),

            const SizedBox(height: 10),

            GestureDetector(
              onTap: pickProfileImage,
              child: const Text(
                "Change Profile Picture",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 25),

            TextField(
              controller: usernameController,
              decoration: const InputDecoration(
                labelText: "Username",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: bioController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Bio",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            MyButton(
              text: _isSaving ? "Saving..." : "Save",
              onTap: _isSaving ? null : saveProfile,
            ),
          ],
        ),
      ),
    );
  }
}
