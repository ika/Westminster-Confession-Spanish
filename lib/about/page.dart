import 'package:confesion_de_fe_de_westminster/about/model.dart';
import 'package:confesion_de_fe_de_westminster/about/queries.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_font.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_italic.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_size.dart';
import 'package:confesion_de_fe_de_westminster/fonts/list.dart';
import 'package:confesion_de_fe_de_westminster/l10n/app_localizations.dart'
    show AppLocalizations;
import 'package:confesion_de_fe_de_westminster/utils/globals.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// About
//late bool themeIsDark;

AbQueries abQueries = AbQueries();

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  AboutPageState createState() => AboutPageState();
}

class AboutPageState extends State<AboutPage> {
  List<About> paragraphs = List<About>.empty();

  @override
  void initState() {
    super.initState();
    //themeIsDark = context.read<ThemeBloc>().state;
  }

  @override
  Widget build(BuildContext context) {
    // final args =
    //     ModalRoute.of(context)!.settings.arguments as PrefPageArguments;

    return FutureBuilder<List<About>>(
      future: abQueries.getParagraphs(),
      builder: (context, AsyncSnapshot<List<About>> snapshot) {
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
                AppLocalizations.of(context)!.about,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListView.builder(
                itemCount: paragraphs.length,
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
