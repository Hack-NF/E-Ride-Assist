import 'package:material_ui/material_ui.dart';
import 'main_shell.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key, this.userName = 'Rider'});
  final String userName;

  @override
  Widget build(BuildContext context) {
    return MainShell(userName: userName);
  }
}
