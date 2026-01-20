import 'package:flutter/material.dart';

class TactileScriptures extends StatefulWidget {
  const TactileScriptures({super.key});

  @override
  State<TactileScriptures> createState() => _TactileScripturesState();
}

class _TactileScripturesState extends State<TactileScriptures> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.brown),
      body: Container(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Help",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Divider(),
            SizedBox(height: 8),
            Container(
              margin: EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.grey,
                  width: 1,
                ), // Outline border
                borderRadius: BorderRadius.circular(2),
              ),
              child: ListTile(
                leading: Icon(Icons.navigate_next),
                title: Text("Searching words with text"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (BuildContext context) {
                        return Text2Word();
                      },
                    ),
                  );
                },
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey, width: 1),
                borderRadius: BorderRadius.circular(2),
              ),
              child: ListTile(
                leading: Icon(Icons.navigate_next),
                title: Text("Searching words with speech"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (BuildContext context) {
                        return Speech2Word();
                      },
                    ),
                  );
                },
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey, width: 1),
                borderRadius: BorderRadius.circular(2),
              ),
              child: ListTile(
                leading: Icon(Icons.navigate_next),
                title: Text("Navigation to other page"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (BuildContext context) {
                        return MenuNavigation();
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Text2Word extends StatelessWidget {
  const Text2Word({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      margin: EdgeInsets.symmetric(vertical: 4),
      child: Scaffold(
        appBar: AppBar(backgroundColor: Colors.brown),
        body: SingleChildScrollView(
          child: Column(
            children: [
              ListTile(
                title: Text(
                  "1. Press the search bar",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Image.asset(
                "lib/assets/manual/t2w1.png",
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.3,
                fit: BoxFit.contain,
              ),
              Divider(),
              ListTile(
                title: Text(
                  "2. Switch Tab",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 0, 0),
                  child: Text(
                    'Press the "Sinama to Cebuano" Tab \nor "Cebuano to Sinama" Tab \nto switch between language',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
              Image.asset(
                "lib/assets/manual/t2w2.png",
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.6,
                fit: BoxFit.contain,
              ),
              Divider(),
              ListTile(
                title: Text(
                  "3. Type the word you want to search",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 0, 0),
                  child: Text(
                    'Press the "X" button in the app bar to clear the text in search bar',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
              Image.asset(
                "lib/assets/manual/t2w3.png",
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.6,
                fit: BoxFit.contain,
              ),
              Divider(),
              ListTile(
                title: Text(
                  "4. Press the tile of desired word",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 0, 0),
                  child: Text(
                    'Press the play button to play the recorded audio of the word',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
              Image.asset(
                "lib/assets/manual/t2w4.png",
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.6,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class Speech2Word extends StatelessWidget {
  const Speech2Word({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      margin: EdgeInsets.symmetric(vertical: 4),
      child: Scaffold(
        appBar: AppBar(backgroundColor: Colors.brown),

        body: SingleChildScrollView(
          child: Column(
            children: [
              ListTile(
                title: Text(
                  "1. Press the Audio Search Button",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Image.asset(
                "lib/assets/manual/s2w1.png",
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.3,
                fit: BoxFit.contain,
              ),
              Divider(),
              ListTile(
                title: Text(
                  "2. Press and Hold the Record Button",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 0, 0),
                  child: Text(
                    'Speak the word you want to search',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
              Image.asset(
                "lib/assets/manual/s2w2.png",
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.6,
                fit: BoxFit.contain,
              ),
              Divider(),
              ListTile(
                title: Text(
                  "3. Release the Button",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 0, 0),
                  child: Text(
                    'Releasing the button will stop the recording',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
              Image.asset(
                "lib/assets/manual/s2w3.png",
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.6,
                fit: BoxFit.contain,
              ),
              Divider(),
              ListTile(
                title: Text(
                  "4. Wait for Result",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 0, 0),
                  child: Text(
                    'If the word has found, it will redirect you to the word',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
              Image.asset(
                "lib/assets/manual/s2w4.png",
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.6,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class MenuNavigation extends StatelessWidget {
  const MenuNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      margin: EdgeInsets.symmetric(vertical: 4),
      child: Scaffold(
        appBar: AppBar(backgroundColor: Colors.brown),
        body: SingleChildScrollView(
          child: Column(
            children: [
              ListTile(
                title: Text(
                  "1. Press the Menu Button",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 0, 0),
                  child: Text(
                    'The button with three short horizontal line stacked with each other in the app bar',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
              Image.asset(
                "lib/assets/manual/tab1.png",
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.3,
                fit: BoxFit.contain,
              ),
              Divider(),
              ListTile(
                title: Text(
                  "2. Press the tile of desired page",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 0, 0),
                  child: Text(
                    'Press Home to go home\nPress Recent to go to recently opened words\nPress Favorite to go to favorite page\nso on...',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
              Image.asset(
                "lib/assets/manual/tab2.png",
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.6,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
