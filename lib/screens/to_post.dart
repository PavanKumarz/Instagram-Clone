import 'package:flutter/material.dart';
import 'package:instagram_clone/screens/caption_screen.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';

class ToPost extends StatefulWidget {
  const ToPost({super.key});

  @override
  State<ToPost> createState() => _ToPostState();
}

class _ToPostState extends State<ToPost> {
  List<AssetEntity> _images = [];
  AssetEntity? _selectedImage;

  @override
  void initState() {
    super.initState();
    _loadGallery();
  }

  Future<void> _loadGallery() async {
    final PermissionState permission =
        await PhotoManager.requestPermissionExtend();

    debugPrint("isAuth: ${permission.isAuth}");
    debugPrint("hasAccess: ${permission.hasAccess}");

    if (!permission.hasAccess) {
      return;
    }

    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      onlyAll: true,
    );

    debugPrint("Albums: ${albums.length}");

    if (albums.isEmpty) return;

    final images = await albums.first.getAssetListPaged(page: 0, size: 200);

    debugPrint("Images: ${images.length}");

    setState(() {
      _images = images;
      if (images.isNotEmpty) {
        _selectedImage = images.first;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "New post",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (_selectedImage == null) return;

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CaptionScreen(image: _selectedImage!),
                ),
              );
            },
            child: const Text(
              "Next",
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 320,
            width: double.infinity,
            child: _selectedImage == null
                ? Container(
                    color: Colors.grey.shade300,
                    child: const Center(child: CircularProgressIndicator()),
                  )
                : AssetEntityImage(
                    _selectedImage!,
                    isOriginal: false,
                    thumbnailSize: const ThumbnailSize(1000, 1000),
                    fit: BoxFit.cover,
                  ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Text(
                  "Recents",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Icon(Icons.arrow_forward_ios, size: 20),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.zero,
              itemCount: _images.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
              ),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedImage = _images[index];
                    });
                  },
                  child: AssetEntityImage(
                    _images[index],
                    isOriginal: false,
                    thumbnailSize: const ThumbnailSize(300, 300),
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
