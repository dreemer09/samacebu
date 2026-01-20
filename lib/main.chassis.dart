import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:samacebu/object.box.dart';
import 'package:samacebu/chassis.corpus.dart';
import 'package:samacebu/chassis.favorite.dart';
import 'package:samacebu/chassis.history.dart';
import 'package:samacebu/chassis.settings.dart';
import 'package:samacebu/chassis.manual.dart';
import 'package:samacebu/chassis.legacy.dart';
import 'package:samacebu/chassis.resonance.dart';

class Chassis extends StatefulWidget {
  const Chassis({super.key, required this.objectBox});
  final ObjectBox objectBox;

  @override
  State<Chassis> createState() => _ChassisState();
}

class _ChassisState extends State<Chassis> with SingleTickerProviderStateMixin {
  final TextEditingController searchController = TextEditingController();
  final ValueNotifier<bool> isSearchActiveNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String> searchTextNotifier = ValueNotifier<String>('');
  final List<Widget> _pages = [];

  late FocusNode searchFocusNode;

  int _selectedPageIndex = 0;
  bool _showFAB = true;

  @override
  void initState() {
    super.initState();
    searchFocusNode = FocusNode();

    searchController.addListener(_onSearchTextChanged);
    searchFocusNode.addListener(_onFocusChange);

    _pages.add(
      Corpus(
        objectBox: widget.objectBox,
        isSearchActiveNotifier: isSearchActiveNotifier,
        searchTextNotifier: searchTextNotifier,
      ),
    );
    _pages.add(
      Chronicle(objectBox: widget.objectBox, searchQuery: searchTextNotifier),
    );
    _pages.add(
      Chosen(objectBox: widget.objectBox, searchQuery: searchTextNotifier),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    searchController.removeListener(_onSearchTextChanged);
    searchFocusNode.removeListener(_onFocusChange);
    isSearchActiveNotifier.dispose();
    super.dispose();
  }

  void _onSearchTextChanged() {
    searchTextNotifier.value = searchController.text;
    isSearchActiveNotifier.value =
        searchController.text.isNotEmpty || searchFocusNode.hasFocus;
  }

  void _onFocusChange() {
    isSearchActiveNotifier.value =
        searchController.text.isNotEmpty || searchFocusNode.hasFocus;
  }

  void _onDrawerItemTapped(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.brown),
              child: Text(
                "SamaCebu",
                style: GoogleFonts.amaticSc(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              selected: _selectedPageIndex == 0,
              selectedTileColor: Colors.brown.shade100,
              onTap: () => _onDrawerItemTapped(0),
            ),

            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Recent'),
              selected: _selectedPageIndex == 1,
              selectedTileColor: Colors.brown.shade100,
              onTap: () => _onDrawerItemTapped(1),
            ),

            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favorite'),
              selected: _selectedPageIndex == 2,
              selectedTileColor: Colors.brown.shade100,
              onTap: () => _onDrawerItemTapped(2),
            ),

            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('About the App'),
              selected: false,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return TheSagaOfAlmostMutuallyAssuredDemise();
                    },
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              selected: false,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return Panel(objectBox: widget.objectBox);
                    },
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Exit'),
              selected: false,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Exit App'),
                      content: const Text('Are you sure you want to exit?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            if (Platform.isAndroid) {
                              SystemNavigator.pop();
                            }
                          },
                          child: const Text('Exit'),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.brown.shade400,
        leading: Builder(
          builder:
              (context) => IconButton(
                icon: ValueListenableBuilder<bool>(
                  valueListenable: isSearchActiveNotifier,
                  builder: (context, isSearchActive, child) {
                    return Icon(isSearchActive ? Icons.close : Icons.menu);
                  },
                ),
                onPressed: () {
                  if (isSearchActiveNotifier.value) {
                    searchFocusNode.unfocus();
                    searchController.clear();
                  } else {
                    Scaffold.of(context).openDrawer();
                  }
                },
              ),
        ),

        title: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),

          child: TextField(
            focusNode: searchFocusNode,
            controller: searchController,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'Press here to search...',
              hintStyle: TextStyle(color: Colors.grey, fontSize: 12),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
              prefixIcon: Icon(Icons.search, color: Colors.grey),
            ),
            style: const TextStyle(color: Colors.black, fontSize: 12),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.help),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return TactileScriptures();
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: _pages[_selectedPageIndex],
      floatingActionButton:
          _showFAB
              ? FloatingActionButton(
                onPressed: () {
                  setState(() {
                    _showFAB = false;
                  });

                  showModalBottomSheet(
                    context: context,
                    isDismissible: false,
                    enableDrag: false,
                    builder: (context) {
                      return Resonance(
                        searchQuery: searchTextNotifier,
                        objectBox: widget.objectBox,
                      );
                    },
                  ).whenComplete(() {
                    setState(() {
                      _showFAB = true;
                    });
                  });
                },
                backgroundColor: Colors.brown.shade400,
                child: const Icon(Icons.mic, color: Colors.white),
              )
              : null,
    );
  }
}
