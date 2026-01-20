import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:samacebu/chassis.entry.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:samacebu/model.decrypt.dart';
import 'package:samacebu/object.box.dart';
import 'package:samacebu/object.entity.dart';

class Resonance extends StatefulWidget {
  const Resonance({
    super.key,
    required this.searchQuery,
    required this.objectBox,
  });

  final ValueNotifier<String> searchQuery;
  final ObjectBox objectBox;

  @override
  State<Resonance> createState() => _ResonanceState();
}

class _ResonanceState extends State<Resonance>
    with SingleTickerProviderStateMixin {
  final AudioRecorder _recorder = AudioRecorder();
  late AnimationController _controller;
  late List<Cebuano> cebu;

  String? _wavPath;
  bool _isRecording = false;
  bool _isProcessing = false;
  String _classificationResult = 'Press and hold to record';
  String detectedWord = "";

  // ! Hugging Face API Constants
  final String _endpointUrl = "";
  final String _apiToken = "";

  @override
  void initState() {
    super.initState();
    cebu = widget.objectBox.cebuBox.getAll();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      final status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        throw 'Microphone permission not granted';
      }

      final dir = await getApplicationDocumentsDirectory();
      _wavPath = '${dir.path}/recording.wav';

      await _recorder.start(
        RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
          bitRate: 256000,
        ),
        path: _wavPath!,
      );

      setState(() {
        _isRecording = true;
        _classificationResult = 'Recording...';
      });
    } catch (e) {
      setState(() => _classificationResult = 'Error: Unable to Record Audio');
    }
  }

  Future<void> _stopRecordingAndClassify() async {
    try {
      await _recorder.stop();
      setState(() {
        _isRecording = false;
        _isProcessing = true;
        _classificationResult = 'Processing audio...';
      });

      await _classifyAudio();
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _classificationResult = 'Error: Failed to Classify Audio';
      });
    }
  }

  Future<void> _classifyAudio() async {
    try {
      if (_wavPath == null) {
        throw 'No recording available';
      }

      setState(() {
        _isProcessing = true;
        _classificationResult = 'Sending to API...';
      });

      File audioFile = File(_wavPath!);
      Uint8List audioBytes = await audioFile.readAsBytes();

      final response = await http.post(
        Uri.parse(_endpointUrl),
        headers: {
          'Authorization': 'Bearer $_apiToken',
          'Content-Type': 'audio/wav',
        },
        body: audioBytes,
      );

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          throw 'Empty response from server';
        }

        // Parse the JSON response
        final dynamic parsedResponse = jsonDecode(response.body);
        Map<String, dynamic> resultMap;

        if (parsedResponse is List) {
          if (parsedResponse.isEmpty) {
            throw 'Empty result list from server';
          }
          resultMap = Map<String, dynamic>.from(parsedResponse[0]);
        } else if (parsedResponse is Map) {
          resultMap = Map<String, dynamic>.from(parsedResponse);
        } else {
          throw 'Unexpected response format: ${parsedResponse.runtimeType}';
        }

        // Extract word value
        int wordIndex;
        if (resultMap.containsKey('word')) {
          var word = resultMap['word'];
          if (word is int) {
            wordIndex = word;
          } else if (word is String) {
            wordIndex = int.tryParse(word) ?? 9999;
          } else if (word == null) {
            wordIndex = 9999;
          } else {
            wordIndex = 9999;
          }
        } else {
          wordIndex = 9999;
        }

        // Extract confidence value
        double confidence = 0.0;
        if (resultMap.containsKey('confidence')) {
          var conf = resultMap['confidence'];
          if (conf is double) {
            confidence = conf;
          } else if (conf is int) {
            confidence = conf.toDouble();
          } else if (conf is String) {
            confidence = double.tryParse(conf) ?? 0.0;
          }
        }

        _s2t(wordIndex, confidence);

        setState(() {
          _isProcessing = false;
          _classificationResult = 'Press and hold to record';
        });
      } else {
        setState(() {
          _isProcessing = false;
          _classificationResult =
              'API Error: ${response.statusCode} - ${response.reasonPhrase}';
        });
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _classificationResult = 'Error: Failed to Classify Audio';
      });
    } finally {
      setState(() {
        widget.searchQuery.value = detectedWord;
      });
    }
  }

  void _s2t(int id, double confidence) {
    final Map<String, String> diacriticsMap = {
      'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a',
      'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
      'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
      'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o',
      'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
      'ñ': 'n',
      'ç': 'c',

      // Add more diacritic if there is anything missed
    };

    try {
      String normalized = deCrypt[id]!
          .toLowerCase()
          .replaceAll("'", "")
          .replaceAll("_", " ")
          .replaceAll("-", "");
      diacriticsMap.forEach((diacritic, base) {
        normalized = normalized.replaceAll(diacritic, base);
      });

      final Cebuano selectedEntry = cebu.firstWhere((entry) {
        String t = entry.word
            .toLowerCase()
            .replaceAll("'", "")
            .replaceAll("_", " ")
            .replaceAll("-", "");
        diacriticsMap.forEach((diacritic, base) {
          t = t.replaceAll(diacritic, base);
        });
        return t == normalized;
      });

      if (confidence > 0.5) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (BuildContext context) {
              return CebuanoEntry(
                initEntry: selectedEntry,
                objectBox: widget.objectBox,
              );
            },
          ),
        );
      } else {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: SizedBox(
                height: 32,
                width: double.infinity,
                child: const Text(
                  "Word not found. Did you meant:",
                  style: TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ),
              content: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey, width: 1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: ListTile(
                  trailing: Icon(Icons.navigate_next),
                  title: Text(selectedEntry.word),
                  subtitle: Text(
                    "Confidence: ${(confidence * 100).toStringAsFixed(2)}%",
                    style: TextStyle(
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (BuildContext context) {
                          return CebuanoEntry(
                            initEntry: selectedEntry,
                            objectBox: widget.objectBox,
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text("Close"),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      _classificationResult = 'Error: Text Normalization Failed';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            alignment: Alignment.topLeft,
            child: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 8),
                Text(_classificationResult),
                const SizedBox(height: 32),
                GestureDetector(
                  onTapDown: (_) {
                    if (!_isProcessing) {
                      _startRecording();
                    }
                  },
                  onTapUp: (_) {
                    if (_isRecording) {
                      _stopRecordingAndClassify();
                    }
                  },
                  onTapCancel: () {
                    if (_isRecording) {
                      _stopRecordingAndClassify();
                    }
                  },
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Transform.scale(
                        scale:
                            _isRecording
                                ? 1.1 + 0.05 * _controller.value
                                : _isProcessing
                                ? 0.9 + 0.05 * _controller.value
                                : 1.0,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color:
                                _isRecording
                                    ? Colors.red
                                    : _isProcessing
                                    ? Colors.amber
                                    : Colors.blueAccent,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isRecording
                                ? Icons.mic
                                : _isProcessing
                                ? Icons.hourglass_top
                                : Icons.mic,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
