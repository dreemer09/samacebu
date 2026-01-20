import 'package:flutter/material.dart';
import 'package:samacebu/chassis.entry.dart';
import 'package:samacebu/object.box.dart';
import 'package:samacebu/object.entity.dart';
import 'package:samacebu/objectbox.g.dart';

class Chosen extends StatefulWidget {
  const Chosen({super.key, required this.objectBox, required this.searchQuery});

  final ObjectBox objectBox;
  final ValueNotifier<String> searchQuery;

  @override
  State<Chosen> createState() => _ChosenState();
}

class _ChosenState extends State<Chosen> with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    setState(() {});
  }

  @override
  void dispose() {
    tabController.removeListener(_handleTabChange);
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 8),
        Text(
          "Favorite Words",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: TabBar(
            controller: tabController,
            tabs: const [
              Tab(text: 'Cebuano to Sinama'),
              Tab(text: 'Sinama to Cebuano'),
            ],
            indicatorSize: TabBarIndicatorSize.tab,
            unselectedLabelColor: Colors.grey,
            labelColor: Colors.black,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(80.0),
              color: Colors.white54,
            ),
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<String>(
            valueListenable: widget.searchQuery,
            builder: (context, searchText, _) {
              return ChosenOne(
                objectBox: widget.objectBox,
                tabIndex: tabController.index,
                search: searchText,
              );
            },
          ),
        ),
      ],
    );
  }
}

class ChosenOne extends StatefulWidget {
  const ChosenOne({
    super.key,
    required this.objectBox,
    required this.tabIndex,
    required this.search,
  });

  final ObjectBox objectBox;
  final String search;
  final int tabIndex;

  @override
  State<ChosenOne> createState() => _ChosenOneState();
}

class _ChosenOneState extends State<ChosenOne> {
  late List<Cebuano> _cebu;
  late List<Sinama> _sama;
  late List<Cebuano> _favCebuanoWords;
  late List<Sinama> _favSinamaWords;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void didUpdateWidget(ChosenOne oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.search != widget.search ||
        oldWidget.tabIndex != widget.tabIndex) {
      _filterResults();
    }
  }

  void _fetchData() {
    setState(() {
      _cebu =
          widget.objectBox.cebuBox
              .query(Cebuano_.favorite.equals(true))
              .build()
              .find();
      _sama =
          widget.objectBox.samaBox
              .query(Sinama_.favorite.equals(true))
              .build()
              .find();

      _favCebuanoWords = _cebu;
      _favSinamaWords = _sama;
    });

    _filterResults();
  }

  void _filterResults() {
    setState(() {
      _favCebuanoWords =
          _cebu
              .where(
                (item) => item.word.toLowerCase().contains(
                  widget.search.toLowerCase(),
                ),
              )
              .toList()
            ..sort((a, b) {
              String query = widget.search.toLowerCase();
              int indexA = a.word.toLowerCase().indexOf(query);
              int indexB = b.word.toLowerCase().indexOf(query);
              return indexA.compareTo(indexB);
            });
      _favSinamaWords =
          _sama
              .where(
                (item) => item.word.toLowerCase().contains(
                  widget.search.toLowerCase(),
                ),
              )
              .toList()
            ..sort((a, b) {
              String query = widget.search.toLowerCase();
              int indexA = a.word.toLowerCase().indexOf(query);
              int indexB = b.word.toLowerCase().indexOf(query);
              return indexA.compareTo(indexB);
            });
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.tabIndex == 0
        ? (_favCebuanoWords.isEmpty
            ? Hollow()
            : ListView.builder(
              itemCount: _favCebuanoWords.length,
              itemBuilder: (context, index) {
                final Cebuano selectedEntry = _cebu.firstWhere(
                  (entry) => entry.word == _favCebuanoWords[index].word,
                );

                return ListTile(
                  title: Text(_favCebuanoWords[index].word),
                  trailing: IconButton(
                    onPressed: () {
                      selectedEntry.favorite = false;
                      widget.objectBox.cebuBox.put(selectedEntry);
                      setState(() {
                        _fetchData();
                      });
                    },
                    icon: Icon(Icons.close),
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
                    ).then((e) {
                      setState(() {
                        _fetchData();
                      });
                    });
                  },
                );
              },
            ))
        : (_favSinamaWords.isEmpty
            ? Hollow()
            : ListView.builder(
              itemCount: _favSinamaWords.length,
              itemBuilder: (context, index) {
                final selectedEntry = _sama.firstWhere(
                  (entry) => entry.word == _favSinamaWords[index].word,
                );

                return ListTile(
                  title: Text(_favSinamaWords[index].word),
                  trailing: IconButton(
                    onPressed: () {
                      selectedEntry.favorite = false;
                      widget.objectBox.samaBox.put(selectedEntry);
                      setState(() {
                        _fetchData();
                      });
                    },
                    icon: Icon(Icons.close),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (BuildContext context) {
                          return SinamaEntry(
                            initEntry: selectedEntry,
                            objectBox: widget.objectBox,
                          );
                        },
                      ),
                    ).then((e) {
                      setState(() {
                        _fetchData();
                      });
                    });
                  },
                );
              },
            ));
  }
}
