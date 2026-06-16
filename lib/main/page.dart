import 'dart:io';
import 'dart:ui';

import 'package:confesion_de_fe_de_westminster/bkmarks/model.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_chapters.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_font.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_italic.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_refs.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_scroll.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_size.dart';
import 'package:confesion_de_fe_de_westminster/fonts/list.dart';
import 'package:confesion_de_fe_de_westminster/main/index.dart';
import 'package:confesion_de_fe_de_westminster/main/model.dart';
import 'package:confesion_de_fe_de_westminster/main/queries.dart';
import 'package:confesion_de_fe_de_westminster/utils/globals.dart';
import 'package:confesion_de_fe_de_westminster/utils/menu.dart';
import 'package:confesion_de_fe_de_westminster/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../l10n/app_localizations.dart';

late bool refsAreOn;
//late bool themeIsDark;
late int indexNumber;
late PageController? pageController;

class ConfPage extends StatefulWidget {
  const ConfPage({super.key});

  @override
  State<ConfPage> createState() => _ConfPageState();
}

class _ConfPageState extends State<ConfPage> {
  ItemScrollController initialScrollController = ItemScrollController();

  @override
  void initState() {
    super.initState();

    refsAreOn = context.read<RefsBloc>().state;
    //themeIsDark = context.read<ThemeBloc>().state;

    indexNumber = context.read<ScrollBloc>().state;
    context.read<ScrollBloc>().add(UpdateScroll(index: 0));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(Duration(milliseconds: Globals.navigatorLongDelay), () {
        if (initialScrollController.isAttached) {
          initialScrollController.scrollTo(
            index: indexNumber,
            duration: Duration(milliseconds: Globals.navigatorLongDelay),
            curve: Curves.easeInOutCubic,
          );
        } else {
          debugPrint("initialScrollController is NOT attached");
        }
      });
    });
  }

  void itemScrollControllerSelector() {
    initialScrollController = ItemScrollController();
  }

  void getPageController() {
    //pageController = PageController(initialPage: pageNumber);
    pageController = PageController(
      initialPage: context.read<ChapterBloc>().state,
    );
  }

  Widget showListTile(Wesminster chapter) {
    return ListTile(
      title: Text(
        chapter.t!,
        style: TextStyle(
          fontFamily: fontsList[context.read<FontBloc>().state],
          fontStyle: (context.read<ItalicBloc>().state)
              ? FontStyle.italic
              : FontStyle.normal,
          fontSize: context.read<SizeBloc>().state,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    //debugPrint("SCROLL TO INDEX ${context.read<ScrollBloc>().state}");

    indexNumber = context.read<ScrollBloc>().state;
    //pageNumber = widget.page;

    getPageController();
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.surface,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          actions: [
            Switch(
              value: refsAreOn,
              onChanged: (bool value) {
                context.read<RefsBloc>().add(ChangeRefs(refsAreOn: value));
                setState(() {
                  refsAreOn = value;
                });
              },
            ),
          ],
          title: BlocBuilder<ChapterBloc, int>(
            builder: (context, state) {
              int p = state + 1;
              return Text(
                "${AppLocalizations.of(context)!.chapter} $p",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              );
            },
          ),
          leading: GestureDetector(
            child: Icon(
              Icons.arrow_back,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            onTap: () {
              Future.delayed(
                Duration(microseconds: Globals.navigatorDelay),
                () {
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const IndexPage(),
                      ),
                    );
                  }
                },
              );
            },
          ),
        ),
        body: FutureBuilder<int>(
          future: WeQueries(refsAreOn).getChapterCount(),
          builder: (BuildContext context, AsyncSnapshot<int> snapshot) {
            if (snapshot.hasData) {
              int chapterCount = snapshot.data!.toInt();
              return ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                  },
                ),
                child: PageView.builder(
                  controller: pageController,
                  itemCount: chapterCount,
                  physics: const BouncingScrollPhysics(),
                  pageSnapping: true,
                  itemBuilder: (BuildContext context, int index) {
                    itemScrollControllerSelector();
                    return Container(
                      padding: const EdgeInsets.all(8.0),
                      child: FutureBuilder<List<Wesminster>>(
                        future: WeQueries(refsAreOn).getChapter(
                          index + 1,
                        ), // index +1 from page controller
                        initialData: const [],
                        builder:
                            (
                              BuildContext context,
                              AsyncSnapshot<List<Wesminster>> snapshot,
                            ) {
                              if (snapshot.hasData) {
                                return ScrollablePositionedList.builder(
                                  itemCount: snapshot.data!.length,
                                  itemScrollController: initialScrollController,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                        final chapter = snapshot.data![index];
                                        return GestureDetector(
                                          child: showListTile(chapter),
                                          onTap: () {
                                            final model = BmModel(
                                              title: tableIndex[chapter.c! - 1],
                                              subtitle: chapter.t!,
                                              doc: 1,
                                              // document one
                                              page: chapter.c!,
                                              para: index,
                                            );

                                            showPopupMenu(context, model);
                                          },
                                        );
                                      },
                                );
                              } else {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                            },
                      ),
                    );
                  },
                  onPageChanged: (index) {
                    // move to next chapter
                    //pageNumber = index + 1;
                    context.read<ChapterBloc>().add(
                      UpdateChapter(chapter: index),
                    );
                  },
                ),
              );
            } else {
              return const Center(child: CircularProgressIndicator());
            }
          },
        ),
      ),
    );
  }
}
