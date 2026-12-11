
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'package:http/http.dart' as http;

class VideoUploadScreen extends StatefulWidget {
  const VideoUploadScreen({super.key});

  @override
  State<VideoUploadScreen> createState() =>
      _VideoUploadScreenState();
}

class _VideoUploadScreenState extends State<VideoUploadScreen> {
  XFile? selectedVideo;
  bool isPicking = false;
  bool isUploading = false;
  String statusMessage = '';

  static const String apiBaseUrl =
      'http://127.0.0.1:5000/api';

  static const Color background = Color(0xFF100D1C);
  static const Color cardColor = Color(0xFF211A35);
  static const Color purple = Color(0xFFA78BFA);
  static const Color muted = Color(0xFFA99DBB);

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _pickVideo() async {
    setState(() {
      isPicking = true;
    });

    try {
      const videoType = XTypeGroup(
        label: 'Videos',
        extensions: ['mp4', 'mov', 'avi', 'mkv', 'webm'],
      );

      final XFile? result = await openFile(
        acceptedTypeGroups: [videoType],
      );

      if (!mounted) return;

      if (result != null) {
        setState(() {
          selectedVideo = result;
          statusMessage = '';
        });
      }
    } catch (e) {
      _showMessage('Unable to select video: $e');
    } finally {
      if (mounted) {
        setState(() {
          isPicking = false;
        });
      }
    }
  }

  Future<void> _uploadVideo() async {
    if (selectedVideo == null) return;

    setState(() {
      isUploading = true;
      statusMessage = 'Uploading match video...';
    });

    try {
      final video = selectedVideo!;
      final fileLength = await video.length();

      // STEP 1: Upload video to Flask.
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$apiBaseUrl/upload-video'),
      );

      request.files.add(
        http.MultipartFile(
          'video',
          video.openRead(),
          fileLength,
          filename: video.name,
        ),
      );

      final streamedResponse = await request.send();

      final uploadResponse =
          await http.Response.fromStream(streamedResponse);

      final uploadData =
          jsonDecode(uploadResponse.body) as Map<String, dynamic>;

      if (uploadResponse.statusCode != 201 ||
          uploadData['status'] != 'success') {
        throw Exception(
          uploadData['message'] ?? 'Video upload failed.',
        );
      }

      // Use the unique filename returned by Flask.
      final storedFilename = uploadData['stored_filename'];

      if (storedFilename is! String ||
          storedFilename.isEmpty) {
        throw Exception(
          'Server did not return the stored video filename.',
        );
      }

      if (!mounted) return;

      // STEP 2: Generate AI heatmap.
      setState(() {
        statusMessage =
            'Video uploaded! AI is analyzing player movements...';
      });

      final analysisResponse = await http
          .post(
            Uri.parse('$apiBaseUrl/generate-heatmap'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'stored_filename': storedFilename,
            }),
          )
          .timeout(const Duration(minutes: 10));

      final analysisData =
          jsonDecode(analysisResponse.body)
              as Map<String, dynamic>;

      if (analysisResponse.statusCode != 200 ||
          analysisData['status'] != 'success') {
        throw Exception(
          analysisData['message'] ??
              'AI heatmap generation failed.',
        );
      }

      if (!mounted) return;

      setState(() {
        statusMessage =
            'AI analysis completed successfully!';
      });

      _showMessage(
        'Video analyzed! Your team heatmap is ready.',
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          statusMessage = 'Processing failed.';
        });
      }

      _showMessage('Upload / analysis failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  String get videoSize {
    if (selectedVideo == null) return '';

    return 'Selected: ${selectedVideo!.name}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Upload Match Video',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: purple.withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.video_library_rounded,
                  size: 65,
                  color: purple,
                ),
                const SizedBox(height: 18),
                const Text(
                  'Upload Your Match',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Select a football match video to begin '
                  'your analysis journey.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: muted,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.cloud_upload_outlined,
                        color: purple,
                        size: 42,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        selectedVideo == null
                            ? 'No video selected'
                            : videoSize,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed:
                              isPicking || isUploading
                                  ? null
                                  : _pickVideo,
                          icon: isPicking
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.folder_open),
                          label: Text(
                            isPicking
                                ? 'Opening...'
                                : 'Browse Videos',
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: purple,
                            side: const BorderSide(
                              color: purple,
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                        selectedVideo == null ||
                                isUploading ||
                                isPicking
                            ? null
                            : _uploadVideo,
                    icon: isUploading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.analytics_outlined),
                    label: Text(
                      isUploading
                          ? 'Processing Video...'
                          : 'Upload & Analyze',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: background,
                      disabledBackgroundColor:
                          purple.withValues(alpha: 0.35),
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                if (statusMessage.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    statusMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: purple,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Supported formats: MP4, MOV, AVI, MKV, WEBM',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
