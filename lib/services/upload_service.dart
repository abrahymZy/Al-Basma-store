import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'imagekit_service.dart';

class UploadService {
  final ImagePicker _picker = ImagePicker();
  final Dio _dio = Dio();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// اختيار صورة واحدة من المعرض
  Future<File?> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      return File(image.path);
    }
    return null;
  }

  /// اختيار أكثر من صورة من المعرض
  Future<List<File>> pickMultipleImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    return images.map((xf) => File(xf.path)).toList();
  }

  /// تحجيم وضغط الصورة
  Future<File?> compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath = p.join(
      dir.path,
      "${DateTime.now().millisecondsSinceEpoch}_compressed.jpg",
    );

    final XFile? result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 85,
      minWidth: 800,
      minHeight: 800,
    );

    if (result != null) {
      return File(result.path);
    }
    return null;
  }

  /// رفع الصورة إلى ImageKit
  Future<String?> uploadToImageKit(File file) async {
    try {
      final authData = ImageKitService.getAuthenticationParameters();

      String fileName = p.basename(file.path);

      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(file.path, filename: fileName),
        "publicKey": dotenv.env['IMAGEKIT_PUBLIC_KEY'] ?? '',
        "signature": authData['signature'],
        "expire": authData['expire'],
        "token": authData['token'],
        "fileName": fileName,
        "folder": "/products",
      });

      Response response = await _dio.post(
        "https://upload.imagekit.io/api/v1/files/upload",
        data: formData,
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data['url'];
      }
    } catch (e) {
      if (e is DioException) {
        final errorData = e.response?.data;
        final statusCode = e.response?.statusCode;

        print("--- ImageKit Error Details ---");
        print("Status Code: $statusCode");
        print("Error Message from Server: $errorData");

        if (statusCode == 403) {
          print(
            "تنبيه: خطأ 403 يعني أن السيرفر رفض الصلاحيات. تأكد من إعدادات Security في لوحة التحكم.",
          );
        }
      } else {
        print("Unexpected Error: $e");
      }
    }
    return null;
  }

  /// رفع قائمة صور إلى ImageKit وإرجاع قائمة الروابط
  Future<List<String>> uploadMultipleToImageKit(List<File> files) async {
    final List<String> urls = [];
    for (final file in files) {
      final compressed = await compressImage(file);
      if (compressed == null) continue;
      final url = await uploadToImageKit(compressed);
      if (url != null) urls.add(url);
    }
    return urls;
  }

  /// حفظ بيانات المنتج في Firestore (مع صور متعددة وملاحظات وقسم)
  Future<bool> saveProductToFirestore({
    required String name,
    required double price,
    required List<String> imageUrls,
    String? notes,
    String? categoryId,
  }) async {
    try {
      await _firestore.collection('products').add({
        'name': name,
        'price': price,
        'images': imageUrls,
        'image': imageUrls.isNotEmpty ? imageUrls.first : '',
        'category_id': categoryId ?? 'عام',
        'total_sold': 0,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print("Error saving product: $e");
      return false;
    }
  }
}
