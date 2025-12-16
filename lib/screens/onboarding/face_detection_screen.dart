import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceDetectionScreen extends StatefulWidget {
  const FaceDetectionScreen({super.key});

  @override
  State<FaceDetectionScreen> createState() => _FaceDetectionScreenState();
}

class _FaceDetectionScreenState extends State<FaceDetectionScreen> {
  final FaceDetector faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: true,
      enableClassification: true,
      minFaceSize: 0.3,
      performanceMode: FaceDetectorMode.fast,
    ),
  );

  late CameraController cameraController;
  bool isCameraInitialized = false;
  bool isDetecting = false;
  List<String> challengeAction = ['smile', 'blink', 'lookRight', 'lookLeft'];
  int currentActionIndex = 0;
  bool waitingForNeutral = false;

  // Detection State
  double? smileProbability;
  double? leftEyeOpenProbability;
  double? rightEyeOpenProbability;
  double? headEulerAngleY;

  @override
  void initState() {
    super.initState();
    challengeAction.shuffle();
    initializeCamera();
  }

  Future<void> initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
    cameraController = CameraController(frontCamera, ResolutionPreset.high, enableAudio: false);
    await cameraController.initialize();
    if (mounted) {
      setState(() {
        isCameraInitialized = true;
        waitingForNeutral = true;
      });
      startFaceDetecting();
    }
  }

  void startFaceDetecting() {
    if (isCameraInitialized) {
      cameraController.startImageStream((CameraImage image) {
        if (!isDetecting) {
          isDetecting = true;
          detectFaces(image).then((_) {
            isDetecting = false;
          });
        }
      });
    }
  }

  Future<void> detectFaces(CameraImage image) async {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: InputImageRotation.rotation270deg, // Adjust based on device
          format: InputImageFormat.nv21,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );

      final faces = await faceDetector.processImage(inputImage);

      if (!mounted) return;
      if (faces.isNotEmpty) {
        final face = faces.first;
        setState(() {
          smileProbability = face.smilingProbability;
          leftEyeOpenProbability = face.leftEyeOpenProbability;
          rightEyeOpenProbability = face.rightEyeOpenProbability;
          headEulerAngleY = face.headEulerAngleY;
        });
        checkPoses(face);
      }
    } catch (e) {
      print("Face detection error: $e");
    }
  }

  void checkPoses(Face face) async {
    if (waitingForNeutral) {
      if (isNeutralPosition(face)) {
        setState(() => waitingForNeutral = false);
      }
      return;
    }

    String currentAction = challengeAction[currentActionIndex];
    bool actionCompleted = false;

    switch (currentAction) {
      case 'smile':
        actionCompleted = (face.smilingProbability ?? 0) > 0.5;
        break;
      case 'blink':
        actionCompleted = (face.leftEyeOpenProbability ?? 1) < 0.2 &&
                          (face.rightEyeOpenProbability ?? 1) < 0.2;
        break;
      case 'lookRight':
        actionCompleted = (face.headEulerAngleY ?? 0) < -20;
        break;
      case 'lookLeft':
        actionCompleted = (face.headEulerAngleY ?? 0) > 20;
        break;
    }

    if (actionCompleted) {
      setState(() => currentActionIndex++);

      if (currentActionIndex >= challengeAction.length) {
        if (cameraController.value.isStreamingImages) {
          await cameraController.stopImageStream();
        }
        if (mounted) {
          // Return TRUE to indicate success
          Navigator.pop(context, true);
        }
        return;
      }
      setState(() => waitingForNeutral = true);
    }
  }

  bool isNeutralPosition(Face face) {
    return ((face.smilingProbability ?? 0) < 0.1) &&
           ((face.leftEyeOpenProbability ?? 0) > 0.7) &&
           ((face.rightEyeOpenProbability ?? 0) > 0.7) &&
           ((face.headEulerAngleY ?? 0).abs() < 10);
  }

  @override
  void dispose() {
    if (isCameraInitialized) {
      cameraController.dispose();
    }
    faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (isCameraInitialized) Positioned.fill(child: CameraPreview(cameraController)),
          
          // Instruction Overlay
          Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    waitingForNeutral 
                      ? "Look straight at the camera" 
                      : "Please ${challengeAction[currentActionIndex].toUpperCase()}",
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Step ${currentActionIndex + 1} / ${challengeAction.length}",
                  style: const TextStyle(color: Colors.white70),
                )
              ],
            ),
          ),
          
          // Debug Overlay (Optional, helps testing)
          Positioned(
            bottom: 30,
            left: 20,
            child: Text(
              "Smile: ${(smileProbability ?? 0).toStringAsFixed(2)}\nHead Y: ${(headEulerAngleY ?? 0).toStringAsFixed(2)}",
              style: const TextStyle(color: Colors.greenAccent),
            ),
          )
        ],
      ),
    );
  }
}