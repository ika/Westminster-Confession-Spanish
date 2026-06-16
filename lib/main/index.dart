import 'dart:io';

import 'package:confesion_de_fe_de_westminster/about/page.dart';
import 'package:confesion_de_fe_de_westminster/bkmarks/page.dart';
import 'package:confesion_de_fe_de_westminster/bloc/bloc_chapters.dart';
import 'package:confesion_de_fe_de_westminster/creeds/page.dart';
import 'package:confesion_de_fe_de_westminster/dort/page.dart';
import 'package:confesion_de_fe_de_westminster/fonts/fonts.dart';
import 'package:confesion_de_fe_de_westminster/main/page.dart';
import 'package:confesion_de_fe_de_westminster/shorter/page.dart';
import 'package:confesion_de_fe_de_westminster/theme/theme.dart';
import 'package:confesion_de_fe_de_westminster/utils/globals.dart';
import 'package:confesion_de_fe_de_westminster/utils/utils.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

part 'drawer.dart';

class IndexPage extends StatefulWidget {
  const IndexPage({super.key});

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> {
  List<String> tableIndex = [];
  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: Utils().getTableIndex(),
      builder: (context, AsyncSnapshot<List<String>> snapshot) {
        if (snapshot.hasData) {
          tableIndex = snapshot.data!;
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (bool didPop, Object? result) async {
              if (didPop) return;
              final bool shouldExit = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(AppLocalizations.of(context)!.exit),
                  content: Text(AppLocalizations.of(context)!.exitMessage),
                  actions: [
                    TextButton(
                      child: Text(
                        AppLocalizations.of(context)!.yes,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                    TextButton(
                      child: Text(
                        AppLocalizations.of(context)!.no,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
              ) ??
                  false;
              if (shouldExit) {
                exit(0);
              }
            },
            child: Scaffold(
            key: scaffoldKey,
            extendBodyBehindAppBar: true,
            drawer: drawerCode(context),
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.surface],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 12, left: 12, right: 12, bottom: 8),
                child: CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      centerTitle: true,
                      floating: true,
                      snap: true,
                      title: Text(
                        AppLocalizations.of(context)!.table,
                        style: TextStyle(fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onPrimary),
                      ),
                      leading: IconButton(
                        icon: Icon(Icons.menu, color: Theme.of(context).colorScheme.onPrimary),
                        onPressed: () {
                          Future.delayed(Duration(milliseconds: Globals.navigatorDelay), () {
                            scaffoldKey.currentState!.openDrawer();
                          });
                        },
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate((BuildContext context, int index) {
                        int num = index + 1;

                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 4,
                          color: Theme.of(context).colorScheme.outline,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            title: Text(
                              '${AppLocalizations.of(context)!.chapter} $num',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                Icon(Icons.linear_scale, color: Theme.of(context).colorScheme.primary),
                                Flexible(
                                  child: RichText(
                                    overflow: TextOverflow.ellipsis,
                                    text: TextSpan(
                                      text: " ${tableIndex[index]}",
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: Icon(Icons.keyboard_arrow_right, color: Theme.of(context).colorScheme.primary, size: 24.0),
                            onTap: () {
                              context.read<ChapterBloc>().add(UpdateChapter(chapter: index));
                              Route route = MaterialPageRoute(builder: (context) => const ConfPage());
                              Future.delayed(Duration(milliseconds: Globals.navigatorDelay), () {
                                if (context.mounted) {
                                  Navigator.push(context, route);
                                }
                              });
                            },
                          ),
                        );
                      }, childCount: tableIndex.length),
                    ),
                  ],
                ),
              ),
            ),
          ),
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
