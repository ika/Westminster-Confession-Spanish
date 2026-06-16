import 'package:confesion_de_fe_de_westminster/bkmarks/model.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_font.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_italic.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_scroll.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_size.dart';
import 'package:confesion_de_fe_de_westminster/dort/model.dart';
import 'package:confesion_de_fe_de_westminster/dort/queries.dart';
import 'package:confesion_de_fe_de_westminster/fonts/list.dart';
import 'package:confesion_de_fe_de_westminster/utils/globals.dart';
import 'package:confesion_de_fe_de_westminster/utils/menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../l10n/app_localizations.dart';

// Dort
//
//late bool themeIsDark;

DortQueries dortQueries = DortQueries();

class DortPage extends StatefulWidget {
  const DortPage({super.key});

  @override
  DortPageState createState() => DortPageState();
}

class DortPageState extends State<DortPage> {
  ItemScrollController initialScrollController = ItemScrollController();

  List<Dort> paragraphs = List<Dort>.empty();

  @override
  void initState() {
    super.initState();

    //themeIsDark = context.read<ThemeBloc>().state;

    int scrollIndex = context.read<ScrollBloc>().state;
    context.read<ScrollBloc>().add(UpdateScroll(index: 0));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(Duration(milliseconds: Globals.navigatorLongDelay), () {
        if (initialScrollController.isAttached) {
          initialScrollController.scrollTo(
            index: scrollIndex,
            duration: Duration(milliseconds: Globals.navigatorLongDelay),
            curve: Curves.easeInOutCubic,
          );
        } else {
          debugPrint("initialScrollController in NOT attached");
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Dort>>(
      future: dortQueries.getParagraphs(),
      builder: (context, AsyncSnapshot<List<Dort>> snapshot) {
        if (snapshot.hasData) {
          paragraphs = snapshot.data!;
          return PopScope(
            canPop: false,
            // onPopInvokedWithResult: (bool didPop, Object? result) {
            //   if (didPop) return;
            //   Navigator.of(context).pop();
            // },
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
              leading: GestureDetector(
                //child: Icon(Icons.arrow_back, color: themeIsDark ? Colors.white : Colors.black),
                child: Icon(
                  Icons.arrow_back,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                onTap: () {
                  Future.delayed(
                    Duration(milliseconds: Globals.navigatorDelay),
                    () {
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  );
                },
              ),
              title: Text(
                AppLocalizations.of(context)!.dort,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ScrollablePositionedList.builder(
                itemCount: paragraphs.length,
                itemScrollController: initialScrollController,
                itemBuilder: (BuildContext context, int index) {
                  return ListTile(
                    title: Text(
                      paragraphs[index].h!,
                      style: TextStyle(
                        fontFamily: fontsList[context.read<FontBloc>().state],
                        fontWeight: FontWeight.w700,
                        fontStyle: (context.read<ItalicBloc>().state)
                            ? FontStyle.italic
                            : FontStyle.normal,
                        fontSize: context.read<SizeBloc>().state,
                      ),
                    ),
                    subtitle: Text(
                      paragraphs[index].t!,
                      style: TextStyle(
                        fontFamily: fontsList[context.read<FontBloc>().state],
                        fontStyle: (context.read<ItalicBloc>().state)
                            ? FontStyle.italic
                            : FontStyle.normal,
                        fontSize: context.read<SizeBloc>().state,
                      ),
                    ),
                    onTap: () {
                      final model = BmModel(
                        title: AppLocalizations.of(context)!.dort,
                        subtitle: paragraphs[index].t!,
                        doc: 4,
                        // Prefrences
                        page: 0,
                        // not used
                        para: index,
                      );

                      //debugPrint(model.para.toString());

                      showPopupMenu(context, model);
                    },
                  );
                },
              ),
            ),
          ),
          );
        } else {
          return const CircularProgressIndicator();
        }
      },
    );
  }
}
