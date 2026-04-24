import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload file
  Future<String> uploadFile({
    required String path,
    required File file,
    String? fileName,
  }) async {
    try {
      final ref = _storage.ref().child(path).child(fileName ?? file.path.split('/').last);
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }

  // Upload from file picker
  Future<String?> uploadFromPicker({
    required String path,
    required String fileName,
  }) async {
    try {
      final result = await FilePicker.pickFiles();
      if (result == null) return null;

      final file = File(result.files.single.path!);
      return await uploadFile(
        path: path,
        file: file,
        fileName: fileName,
      );
    } catch (e) {
      throw Exception('Failed to pick and upload file: $e');
    }
  }

  // Delete file
  Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete file: $e');
    }
  }

  // Get download URL
  Future<String> getDownloadURL(String filePath) async {
    try {
      return await _storage.ref(filePath).getDownloadURL();
    } catch (e) {
      throw Exception('Failed to get download URL: $e');
    }
  }

  // List files in directory
  Future<List<String>> listFiles(String path) async {
    try {
      final result = await _storage.ref(path).listAll();
      final urls = <String>[];
      for (var item in result.items) {
        urls.add(await item.getDownloadURL());
      }
      return urls;
    } catch (e) {
      throw Exception('Failed to list files: $e');
    }
  }
}
