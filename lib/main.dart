import 'dart:async';
import 'package:flutter/material.dart';
import 'package:samacebu/main.chassis.dart';
import 'package:samacebu/entity.cebuano.dart';
import 'package:samacebu/entity.sinama.dart';
import 'package:samacebu/object.box.dart';
import 'package:samacebu/object.entity.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final objectBox = await ObjectBox.create();
  runApp(Core(objectBox: objectBox));
}

class Core extends StatefulWidget {
  const Core({super.key, required this.objectBox});

  final ObjectBox objectBox;

  @override
  State<Core> createState() => _CoreState();
}

class _CoreState extends State<Core> {
  @override
  void initState() {
    super.initState();
    if (widget.objectBox.panelBox.isEmpty()) {
      widget.objectBox.panelBox.put(Settings(falsiID: 1));
    }
    if (widget.objectBox.temporalBox.isEmpty()) {
      widget.objectBox.temporalBox.put(History(falsiID: 1));
    }
    if (widget.objectBox.cebuBox.isEmpty()) {
      initCebuEntries(widget.objectBox);
    }
    if (widget.objectBox.samaBox.isEmpty()) {
      initSamaEntries(widget.objectBox);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Chassis(objectBox: widget.objectBox),
    );
  }
}
