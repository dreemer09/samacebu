import 'package:flutter/material.dart';
import 'package:samacebu/object.box.dart';
import 'package:samacebu/object.entity.dart';
import 'package:samacebu/objectbox.g.dart';

class Panel extends StatefulWidget {
  const Panel({super.key, required this.objectBox});

  final ObjectBox objectBox;

  @override
  State<Panel> createState() => _PanelState();
}

class _PanelState extends State<Panel> {
  late Settings _settings;

  @override
  void initState() {
    super.initState();
    _settings =
        widget.objectBox.panelBox
            .query(Settings_.falsiID.equals(1))
            .build()
            .findFirst()!;
  }

  Future<bool> confirmBox(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmation'),
          content: const Text('Are you sure you want to proceed?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    _settings;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.brown.shade400),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Settings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () async {
                  if (await confirmBox(context)) {
                    History temporal =
                        widget.objectBox.temporalBox
                            .query(History_.falsiID.equals(1))
                            .build()
                            .findFirst()!;

                    temporal.cebuWords.clear();
                    temporal.samaWords.clear();
                    widget.objectBox.temporalBox.put(temporal);
                  }
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Colors.grey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Clear All Recent Words',
                  style: const TextStyle(color: Colors.black),
                ),
              ),
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () async {
                  if (await confirmBox(context)) {
                    List<Cebuano> cebu =
                        widget.objectBox.cebuBox
                            .query(Cebuano_.favorite.equals(true))
                            .build()
                            .find();

                    List<Sinama> sama =
                        widget.objectBox.samaBox
                            .query(Sinama_.favorite.equals(true))
                            .build()
                            .find();

                    for (Cebuano c in cebu) {
                      c.favorite = false;
                      widget.objectBox.cebuBox.put(c);
                    }

                    for (Sinama s in sama) {
                      s.favorite = false;
                      widget.objectBox.samaBox.put(s);
                    }
                  }
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Colors.grey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Clear All Favorites',
                  style: const TextStyle(color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
