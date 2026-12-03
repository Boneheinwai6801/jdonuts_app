import 'package:material_ui/material_ui.dart';

/// Temporary screen used until each real screen is built.
class PlaceholderScreen extends StatelessWidget {
  const new(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(title)));
}
