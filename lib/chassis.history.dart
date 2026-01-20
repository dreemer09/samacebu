import 'package:flutter/material.dart';
import 'package:samacebu/chassis.entry.dart';
import 'package:samacebu/object.box.dart';
import 'package:samacebu/object.entity.dart';
import 'package:samacebu/objectbox.g.dart';

class Chronicle extends StatefulWidget {
  const Chronicle({
    super.key,
    required this.objectBox,
    required this.searchQuery,
  });

  final ObjectBox objectBox;
  final ValueNotifier<String> searchQuery;

  @override
  State<Chronicle> createState() => _ChronicleState();
}

class _ChronicleState extends State<Chronicle>
    with SingleTickerProviderStateMixin {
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
          "Recent Words",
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
              return TimeStream(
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

class TimeStream extends StatefulWidget {
  const TimeStream({
    super.key,
    required this.objectBox,
    required this.tabIndex,
    required this.search,
  });

  final ObjectBox objectBox;
  final String search;
  final int tabIndex;

  @override
  State<TimeStream> createState() => _TimeStreamState();
}

class _TimeStreamState extends State<TimeStream> {
  late List<Cebuano> _cebu;
  late List<Sinama> _sama;
  late List<Cebuano> _historicCebuanoWords;
  late List<Sinama> _historicSinamaWords;
  late History _history;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void didUpdateWidget(TimeStream oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.search != widget.search ||
        oldWidget.tabIndex != widget.tabIndex) {
      _filterResults();
    }
  }

  void _fetchData() {
    setState(() {
      _history =
          widget.objectBox.temporalBox
              .query(History_.falsiID.equals(1))
              .build()
              .findFirst()!;

      _cebu =
          _history.cebuWords
              .map((id) {
                return widget.objectBox.cebuBox
                    .query(Cebuano_.falsiID.equals(id))
                    .build()
                    .findFirst();
              })
              .whereType<Cebuano>()
              .toList();

      _sama =
          _history.samaWords
              .map((id) {
                return widget.objectBox.samaBox
                    .query(Sinama_.falsiID.equals(id))
                    .build()
                    .findFirst();
              })
              .whereType<Sinama>()
              .toList();
    });

    _filterResults();
  }

  void _filterResults() {
    setState(() {
      _historicCebuanoWords =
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

      _historicSinamaWords =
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
        ? (_historicCebuanoWords.isEmpty
            ? Hollow()
            : ListView.builder(
              itemCount: _historicCebuanoWords.length,
              itemBuilder: (context, index) {
                final Cebuano selectedEntry = _cebu.firstWhere(
                  (entry) => entry == _historicCebuanoWords[index],
                );

                return ListTile(
                  title: Text(_historicCebuanoWords[index].word),
                  trailing: IconButton(
                    onPressed: () {
                      _history.cebuWords.remove(selectedEntry.falsiID);
                      widget.objectBox.temporalBox.put(_history);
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
        : (_historicSinamaWords.isEmpty
            ? Hollow()
            : ListView.builder(
              itemCount: _historicSinamaWords.length,
              itemBuilder: (context, index) {
                final Sinama selectedEntry = _sama.firstWhere(
                  (entry) => entry == _historicSinamaWords[index],
                );

                return ListTile(
                  title: Text(_historicSinamaWords[index].word),
                  trailing: IconButton(
                    onPressed: () {
                      _history.samaWords.remove(selectedEntry.falsiID);
                      widget.objectBox.temporalBox.put(_history);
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
