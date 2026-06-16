import 'package:confesion_de_fe_de_westminster/bkmarks/model.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_font.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_italic.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_scroll.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_size.dart';
import 'package:confesion_de_fe_de_westminster/fonts/list.dart';
import 'package:confesion_de_fe_de_westminster/shorter/model.dart';
import 'package:confesion_de_fe_de_westminster/shorter/queries.dart';
import 'package:confesion_de_fe_de_westminster/utils/globals.dart';
import 'package:confesion_de_fe_de_westminster/utils/menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../l10n/app_localizations.dart';

// Shorter Catechism

ShorterQueries shorterQueries = ShorterQueries();

//late bool themeIsDark;

class ShorterPage extends StatefulWidget {
  const ShorterPage({super.key});

  @override
  ShorterPageState createState() => ShorterPageState();
}

class ShorterPageState extends State<ShorterPage> {
  ItemScrollController initialScrollController = ItemScrollController();

  List<Shorter> paragraphs = List<Shorter>.empty();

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
    // final args =
    //     ModalRoute.of(context)!.settings.arguments as PrefPageArguments;

    return FutureBuilder<List<Shorter>>(
      future: shorterQueries.getShorter(),
      builder: (context, AsyncSnapshot<List<Shorter>> snapshot) {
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
                AppLocalizations.of(context)!.catechism,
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
                      paragraphs[index].h,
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
                      paragraphs[index].t,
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
                        title: AppLocalizations.of(context)!.catechism,
                        subtitle:
                            "${paragraphs[index].h} ${paragraphs[index].t}",
                        doc: 3,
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
