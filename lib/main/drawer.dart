part of 'index.dart';

// Reusable drawer item widget
class _DrawerItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _DrawerItem({required this.title, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      onTap: onTap,
    );
  }
}

// Helper function for navigation
void _navigateTo(BuildContext context, Widget page) {
  Navigator.pop(context); // Close the drawer
  // Push the new route after a short delay to allow the drawer to close smoothly
  Future.delayed(const Duration(milliseconds: 200), () {
    if (context.mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (ctx) => page));
    }
  });
}

Widget drawerCode(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;

  return Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.index,
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer, fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        _DrawerItem(icon: Icons.bookmark, title: l10n.bookmarks, onTap: () => _navigateTo(context, const BMMarksPage())),
        _DrawerItem(icon: Icons.book, title: l10n.creeds, onTap: () => _navigateTo(context, const CreedsPage())),
        _DrawerItem(icon: Icons.school, title: l10n.catechism, onTap: () => _navigateTo(context, const ShorterPage())),
        _DrawerItem(icon: Icons.gavel, title: l10n.dort, onTap: () => _navigateTo(context, const DortPage())),
        _DrawerItem(icon: Icons.font_download, title: l10n.fonts, onTap: () => _navigateTo(context, const FontsPage())),
        _DrawerItem(icon: Icons.palette, title: l10n.switcher, onTap: () => _navigateTo(context, const ThemePage())),
        _DrawerItem(icon: Icons.info, title: l10n.about, onTap: () => _navigateTo(context, const AboutPage())),
        if (Platform.isAndroid)
          _DrawerItem(
            icon: Icons.share,
            title: l10n.share,
            onTap: () {
              Navigator.pop(context);
              SharePlus.instance.share(
                ShareParams(
                  uri: Uri.parse('https://play.google.com/store/apps/details?id=org.armstrong.ika.confesion_de_fe_de_westminster'),
                ),
              );
            },
          ),
      ],
    ),
  );
}
