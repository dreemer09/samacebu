import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:samacebu/object.box.dart';
import 'package:samacebu/object.entity.dart';
import 'package:samacebu/objectbox.g.dart';

class CebuanoEntry extends StatefulWidget {
  const CebuanoEntry({
    super.key,
    required this.initEntry,
    required this.objectBox,
  });

  final ObjectBox objectBox;
  final Cebuano initEntry;

  @override
  State<CebuanoEntry> createState() => _CebuanoEntryState();
}

class _CebuanoEntryState extends State<CebuanoEntry> {
  late List<Sinama> _sama;
  final AudioPlayer _audioPlayer = AudioPlayer();
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  // Track currently playing audio source
  String _currentlyPlayingPath = '';
  bool _isAudioPlaying = false;

  @override
  void initState() {
    super.initState();
    _sama =
        widget.objectBox.samaBox
            .query(Sinama_.falsiID.oneOf(widget.initEntry.translation))
            .build()
            .find();

    _audioPlayer.durationStream.listen((d) {
      if (d != null) {
        setState(() => _duration = d);
      }
    });

    _audioPlayer.positionStream.listen((p) {
      setState(() => _position = p);
    });

    _audioPlayer.playerStateStream.listen((state) {
      setState(() {
        _isAudioPlaying = state.playing;
        if (!state.playing) {
          _currentlyPlayingPath = '';
        }
      });
    });

    _audioPlayer.processingStateStream.listen((processingState) {
      if (processingState == ProcessingState.completed) {
        setState(() {
          _isAudioPlaying = false;
          _currentlyPlayingPath = '';
        });
      }
    });
  }

  Future<void> _playAudio(String audioPath) async {
    try {
      if (_currentlyPlayingPath == audioPath && _isAudioPlaying) {
        await _audioPlayer.pause();
        setState(() {
          _isAudioPlaying = false;
        });
        return;
      }

      if (_isAudioPlaying && _currentlyPlayingPath != '') {
        setState(() {
          _currentlyPlayingPath = '';
        });
      }

      setState(() {
        _currentlyPlayingPath = audioPath;
      });
      await _audioPlayer.setAsset(audioPath);
      await _audioPlayer.play();
    } on PlatformException {
      debugPrint('Error: Audio file not found - $audioPath');
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  bool _isPathPlaying(String path) {
    return _isAudioPlaying && _currentlyPlayingPath == path;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.brown.shade400,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value:
                _duration.inMilliseconds > 0
                    ? _position.inMilliseconds / _duration.inMilliseconds
                    : 0.0,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.greenAccent),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            Text(
              'Cebuano',
              style: const TextStyle(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.initEntry.word,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      widget.initEntry.favorite = !widget.initEntry.favorite;
                      widget.objectBox.cebuBox.put(widget.initEntry);
                    });
                  },
                  icon: Icon(
                    widget.initEntry.favorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: widget.initEntry.favorite ? Colors.red : Colors.grey,
                  ),
                ),
                const SizedBox(width: 64),
                IconButton(
                  onPressed: () => _playAudio(widget.initEntry.vLocation),
                  icon: Icon(
                    _isPathPlaying(widget.initEntry.vLocation)
                        ? Icons.pause
                        : Icons.play_arrow,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(thickness: 4),
            const SizedBox(height: 8),
            Text(
              'Sinama Translation',
              style: const TextStyle(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _sama.length,
                itemBuilder: (context, index) {
                  return Column(
                    children: [
                      Text(
                        _sama[index].word,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _sama[index].favorite = !_sama[index].favorite;
                                widget.objectBox.samaBox.put(_sama[index]);
                              });
                            },
                            icon: Icon(
                              _sama[index].favorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color:
                                  _sama[index].favorite
                                      ? Colors.red
                                      : Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 64),
                          IconButton(
                            onPressed: () => _playAudio(_sama[index].vLocation),
                            icon: Icon(
                              _isPathPlaying(_sama[index].vLocation)
                                  ? Icons.pause
                                  : Icons.play_arrow,
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                    ],
                  );
                },
              ),
            ),
            const Divider(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}

class SinamaEntry extends StatefulWidget {
  const SinamaEntry({
    super.key,
    required this.initEntry,
    required this.objectBox,
  });

  final ObjectBox objectBox;
  final Sinama initEntry;

  @override
  State<SinamaEntry> createState() => _SinamaEntryState();
}

class _SinamaEntryState extends State<SinamaEntry> {
  late List<Cebuano> _cebu;
  final AudioPlayer _audioPlayer = AudioPlayer();
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  String _currentlyPlayingPath = '';
  bool _isAudioPlaying = false;

  @override
  void initState() {
    super.initState();
    _cebu =
        widget.objectBox.cebuBox
            .query(Cebuano_.falsiID.oneOf(widget.initEntry.translation))
            .build()
            .find();

    _audioPlayer.durationStream.listen((d) {
      if (d != null) {
        setState(() => _duration = d);
      }
    });

    _audioPlayer.positionStream.listen((p) {
      setState(() => _position = p);
    });

    _audioPlayer.playerStateStream.listen((state) {
      setState(() {
        _isAudioPlaying = state.playing;
        if (!state.playing) {
          _currentlyPlayingPath = '';
        }
      });
    });

    _audioPlayer.processingStateStream.listen((processingState) {
      if (processingState == ProcessingState.completed) {
        setState(() {
          _isAudioPlaying = false;
          _currentlyPlayingPath = '';
        });
      }
    });
  }

  Future<void> _playAudio(String audioPath) async {
    try {
      if (_currentlyPlayingPath == audioPath && _isAudioPlaying) {
        await _audioPlayer.pause();
        setState(() {
          _isAudioPlaying = false;
        });
        return;
      }

      if (_isAudioPlaying && _currentlyPlayingPath != '') {
        setState(() {
          _currentlyPlayingPath = '';
        });
      }

      setState(() {
        _currentlyPlayingPath = audioPath;
      });
      await _audioPlayer.setAsset(audioPath);
      await _audioPlayer.play();
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  bool _isPathPlaying(String path) {
    return _isAudioPlaying && _currentlyPlayingPath == path;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.brown.shade400,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value:
                _duration.inMilliseconds > 0
                    ? _position.inMilliseconds / _duration.inMilliseconds
                    : 0.0,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.greenAccent),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            Text(
              'Sinama',
              style: const TextStyle(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.initEntry.word,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      widget.initEntry.favorite = !widget.initEntry.favorite;
                      widget.objectBox.samaBox.put(widget.initEntry);
                    });
                  },
                  icon: Icon(
                    widget.initEntry.favorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: widget.initEntry.favorite ? Colors.red : Colors.grey,
                  ),
                ),
                const SizedBox(width: 64),
                IconButton(
                  onPressed: () => _playAudio(widget.initEntry.vLocation),
                  icon: Icon(
                    _isPathPlaying(widget.initEntry.vLocation)
                        ? Icons.pause
                        : Icons.play_arrow,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(thickness: 4),
            const SizedBox(height: 8),
            Text(
              'Cebuano Translation',
              style: const TextStyle(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _cebu.length,
                itemBuilder: (context, index) {
                  return Column(
                    children: [
                      Text(
                        _cebu[index].word,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _cebu[index].favorite = !_cebu[index].favorite;
                                widget.objectBox.cebuBox.put(_cebu[index]);
                              });
                            },
                            icon: Icon(
                              _cebu[index].favorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color:
                                  _cebu[index].favorite
                                      ? Colors.red
                                      : Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 64),
                          IconButton(
                            onPressed: () => _playAudio(_cebu[index].vLocation),
                            icon: Icon(
                              _isPathPlaying(_cebu[index].vLocation)
                                  ? Icons.pause
                                  : Icons.play_arrow,
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                    ],
                  );
                },
              ),
            ),
            const Divider(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}

class Hollow extends StatelessWidget {
  const Hollow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text("No Results"));
  }
}
