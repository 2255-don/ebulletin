import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final currentRoute = ModalRoute.of(context)?.settings.name ?? '/';

    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.school, color: Colors.white, size: 40),
                SizedBox(height: 8),
                Text(
                  'eBulletin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Gestion des bulletins',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _DrawerItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Tableau de bord',
                  route: '/',
                  isActive: currentRoute == '/',
                ),
                _DrawerItem(
                  icon: Icons.people_outlined,
                  label: 'Eleves',
                  route: '/students',
                  isActive: currentRoute == '/students',
                ),
                _DrawerItem(
                  icon: Icons.book_outlined,
                  label: 'Matieres',
                  route: '/subjects',
                  isActive: currentRoute == '/subjects',
                ),
                _DrawerItem(
                  icon: Icons.description_outlined,
                  label: 'Notes',
                  route: '/grades',
                  isActive: currentRoute == '/grades',
                ),
                _DrawerItem(
                  icon: Icons.bar_chart_outlined,
                  label: 'Bulletins',
                  route: '/report-cards',
                  isActive: currentRoute == '/report-cards',
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'v1.0.0 - Phase I',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final bool isActive;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return ListTile(
      leading: Icon(icon, color: isActive ? primary : null),
      title: Text(
        label,
        style: isActive
            ? TextStyle(fontWeight: FontWeight.w600, color: primary)
            : null,
      ),
      selected: isActive,
      selectedTileColor: primary.withValues(alpha: 0.1),
      onTap: () {
        Navigator.pop(context);
        if (!isActive) {
          Navigator.pushReplacementNamed(context, route);
        }
      },
    );
  }
}
