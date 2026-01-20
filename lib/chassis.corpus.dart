import 'package:flutter/material.dart';
import 'package:samacebu/object.box.dart';
import 'package:samacebu/object.entity.dart';
import 'package:samacebu/chassis.entry.dart';
import 'package:samacebu/objectbox.g.dart';
import 'package:google_fonts/google_fonts.dart';

class Corpus extends StatefulWidget {
  const Corpus({
    super.key,
    required this.objectBox,
    required this.isSearchActiveNotifier,
    required this.searchTextNotifier,
  });

  final ObjectBox objectBox;
  final ValueNotifier<bool> isSearchActiveNotifier;
  final ValueNotifier<String> searchTextNotifier;

  @override
  State<Corpus> createState() => _CorpusState();
}

class _CorpusState extends State<Corpus> with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(_handleTabChange);
  }

  @override
  void dispose() {
    tabController.removeListener(_handleTabChange);
    tabController.dispose();
    super.dispose();
  }

  void _handleTabChange() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.isSearchActiveNotifier,
      builder: (context, isSearchActive, _) {
        return ValueListenableBuilder<String>(
          valueListenable: widget.searchTextNotifier,
          builder: (context, searchText, _) {
            final currentTabIndex = tabController.index;

            return isSearchActive
                ? Column(
                  children: [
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
                      child: Ledger(
                        searchQuery: searchText,
                        tabIndex: currentTabIndex,
                        objectBox: widget.objectBox,
                      ),
                    ),
                  ],
                )
                : const Facade();
          },
        );
      },
    );
  }
}

class Facade extends StatelessWidget {
  const Facade({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "SamaCebu",
            style: GoogleFonts.amaticSc(
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),

          Image.asset(
            "lib/assets/LOGOMEGA.png",
            width: 250,
            height: 250,
            fit: BoxFit.cover,
          ),

          const SizedBox(height: 16),

          Text(
            "© Copyright 2025 | All Rights Reserved",
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class Ledger extends StatefulWidget {
  const Ledger({
    super.key,
    required this.searchQuery,
    required this.tabIndex,
    required this.objectBox,
  });

  final ObjectBox objectBox;
  final String searchQuery;
  final int tabIndex;

  @override
  State<Ledger> createState() => _LedgerState();
}

class _LedgerState extends State<Ledger> {
  late List<Cebuano> _cebu;
  late List<Sinama> _sama;
  late List<Cebuano> filteredCebu;
  late List<Sinama> filteredSama;
  late History _history;
  late ScrollController _scrollController01;
  late ScrollController _scrollController02;

  @override
  void initState() {
    super.initState();
    _scrollController01 = ScrollController();
    _scrollController02 = ScrollController();
    _fetchData();
  }

  @override
  void dispose() {
    _scrollController01.dispose();
    _scrollController02.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(Ledger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery ||
        oldWidget.tabIndex != widget.tabIndex) {
      _filterResults();
    }
  }

  void _fetchData() {
    setState(() {
      _cebu = widget.objectBox.cebuBox.getAll();
      _sama = widget.objectBox.samaBox.getAll();
      _history =
          widget.objectBox.temporalBox
              .query(History_.falsiID.equals(1))
              .build()
              .findFirst()!;
    });

    _filterResults();
  }

  // * CURRENTLY: *
  // * Filters the word lists by search query
  // * Sorts the results to prioritize matches at the word's beginning.
  // * Normalize diacritics

  // ? regex for (u/o, l/r, j/y) interchange

  void _filterResults() {
    setState(() {
      String normalizedQuery = _normalizeText(widget.searchQuery);

      filteredCebu =
          _cebu
              .where(
                (item) => _normalizeText(item.word).contains(normalizedQuery),
              )
              .toList();

      filteredSama =
          _sama
              .where(
                (item) => _normalizeText(item.word).contains(normalizedQuery),
              )
              .toList();

      if (widget.searchQuery.isNotEmpty) {
        filteredCebu.sort((a, b) {
          int indexA = _normalizeText(a.word).indexOf(normalizedQuery);
          int indexB = _normalizeText(b.word).indexOf(normalizedQuery);
          return indexA.compareTo(indexB);
        });

        filteredSama.sort((a, b) {
          int indexA = _normalizeText(a.word).indexOf(normalizedQuery);
          int indexB = _normalizeText(b.word).indexOf(normalizedQuery);
          return indexA.compareTo(indexB);
        });
      }
    });
  }

  String _normalizeText(String text) {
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

    String normalized = text.toLowerCase().replaceAll("'", "");
    diacriticsMap.forEach((diacritic, base) {
      normalized = normalized.replaceAll(diacritic, base);
    });

    return normalized;
  }

  void addHistoryCebu(Cebuano selectedEntry) {
    if (_history.cebuWords.contains(selectedEntry.falsiID)) {
      List<int> updatedList = _history.cebuWords.toList();
      updatedList.remove(selectedEntry.falsiID);
      updatedList.insert(0, selectedEntry.falsiID);
      _history.cebuWords = updatedList.take(50).toList();
    } else {
      _history.cebuWords =
          [selectedEntry.falsiID, ..._history.cebuWords].take(50).toList();
    }
    widget.objectBox.temporalBox.put(_history);
  }

  void addHistorySama(Sinama selectedEntry) {
    if (_history.samaWords.contains(selectedEntry.falsiID)) {
      List<int> updatedList = _history.samaWords.toList();
      updatedList.remove(selectedEntry.falsiID);
      updatedList.insert(0, selectedEntry.falsiID);
      _history.samaWords = updatedList.take(50).toList();
    } else {
      _history.samaWords =
          [selectedEntry.falsiID, ..._history.samaWords].take(50).toList();
    }
    widget.objectBox.temporalBox.put(_history);
  }

  @override
  Widget build(BuildContext context) {
    return widget.tabIndex == 0
        ? (filteredCebu.isEmpty
            ? Hollow()
            : ListView.builder(
              controller: _scrollController01,
              itemCount: filteredCebu.length,
              itemBuilder: (context, index) {
                final Cebuano selectedEntry = _cebu.firstWhere(
                  (entry) => entry == filteredCebu[index],
                );

                return ListTile(
                  title: Text(filteredCebu[index].word),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (BuildContext context) {
                          addHistoryCebu(selectedEntry);
                          return CebuanoEntry(
                            initEntry: selectedEntry,
                            objectBox: widget.objectBox,
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ))
        : (filteredSama.isEmpty
            ? Hollow()
            : ListView.builder(
              controller: _scrollController02,
              itemCount: filteredSama.length,
              itemBuilder: (context, index) {
                final selectedEntry = _sama.firstWhere(
                  (entry) => entry.word == filteredSama[index].word,
                );

                return ListTile(
                  title: Text(filteredSama[index].word),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (BuildContext context) {
                          addHistorySama(selectedEntry);
                          return SinamaEntry(
                            initEntry: selectedEntry,
                            objectBox: widget.objectBox,
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ));
  }
}
