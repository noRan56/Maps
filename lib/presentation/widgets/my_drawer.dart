import 'package:flutter/material.dart';
import 'package:maps/constants/Colors.dart';
import 'package:maps/presentation/screens/history_places.dart';

class MyDrawer extends StatelessWidget {
  final Function(double lat, double lon) onPlaceSelected;

  const MyDrawer({super.key, required this.onPlaceSelected});

  Widget buildDrawerHeader(context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(70, 10, 70, 10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.blue[100],
          ),
          child: Image.asset(
            "assets/nory.png",
            fit: BoxFit.cover,
            width: 100,
            height: 100,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Noran Yasser',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        const Text(
          '010-53-9oo',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget buildDrawerListItem({
    required IconData leadingIcon,
    required String title,
    Widget? trailing,
    Function()? onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(leadingIcon, color: color ?? MyColors.myblue),
      title: Text(title),
      trailing: trailing ??
          Icon(
            Icons.arrow_right,
            color: MyColors.myblue,
          ),
      onTap: onTap,
    );
  }

  Widget buildDrawerListItemDivider() {
    return const Divider(height: 0, thickness: 1, indent: 18, endIndent: 24);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 260,
            child: DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue[100]),
              child: buildDrawerHeader(context),
            ),
          ),
          buildDrawerListItem(leadingIcon: Icons.person, title: 'My Profile'),
          buildDrawerListItemDivider(),
          buildDrawerListItem(
            leadingIcon: Icons.history,
            title: 'Place History',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HistoryPlacesScreen(
                    onPlaceSelected: (lat, lon) {
                      Navigator.pop(context); // close drawer
                      onPlaceSelected(lat, lon); // call MapScreen callback
                    },
                  ),
                ),
              );
            },
          ),
          buildDrawerListItemDivider(),
          buildDrawerListItem(leadingIcon: Icons.settings, title: 'Settings'),
          buildDrawerListItemDivider(),
          buildDrawerListItem(leadingIcon: Icons.help, title: 'Help'),
          buildDrawerListItemDivider(),
          const SizedBox(height: 220),
          ListTile(
            leading:
                Text("Follow us ", style: TextStyle(color: Colors.grey[600])),
          ),
        ],
      ),
    );
  }
}
