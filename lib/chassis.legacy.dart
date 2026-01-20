import 'package:flutter/material.dart';

class TheSagaOfAlmostMutuallyAssuredDemise extends StatefulWidget {
  const TheSagaOfAlmostMutuallyAssuredDemise({super.key});

  @override
  State<TheSagaOfAlmostMutuallyAssuredDemise> createState() =>
      _TheSagaOfAlmostMutuallyAssuredDemiseState();
}

class _TheSagaOfAlmostMutuallyAssuredDemiseState
    extends State<TheSagaOfAlmostMutuallyAssuredDemise> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.brown.shade400),
      body: Container(
        padding: EdgeInsets.all(8),
        margin: EdgeInsets.symmetric(vertical: 4),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text(
                "SamaCebu",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
              ),
              Divider(thickness: 4, color: Colors.black),
              ListTile(
                leading: Icon(Icons.help),
                title: Text(
                  "The SamaCebu Translator aimed to facilitate translation between Cebuano and Sinama languages through three core features: text-to-text translation, text-to-speech conversion, and speech-to-text recognition.",
                  style: TextStyle(fontSize: 12),
                  textAlign: TextAlign.justify,
                ),
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.settings),
                title: Text(
                  "The System Requirements: \n\nThe apk of the application has size of 161 MB, occupying up to maximum of 200 MB upon installation. The application works for Android Version 7 (Nougat) up to the current latest Android Version 16 (Baklava)",
                  style: TextStyle(fontSize: 12),
                  textAlign: TextAlign.justify,
                ),
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.people),
                title: Text(
                  "The Developers:\n> Mark Justine Corpuz \n> Andrei Raphel Amang \n> Mark Angelou Idusma \n> Violy Joy Julapong \n> Dr. Deanne Cameren Evangelista \n> Ms. Editha Legadong \n> Dr. Agustina Doloritos \n\nCollaborator: \n> Mrs. Briellena M. Luega",
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
