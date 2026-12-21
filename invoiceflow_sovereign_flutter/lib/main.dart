import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'app.dart';
import 'client.dart';
import 'state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();
  await initializeClient();
  runApp(const SovereignRoot());
}

class SovereignRoot extends StatefulWidget {
  const SovereignRoot({super.key});

  @override
  State<SovereignRoot> createState() => _SovereignRootState();
}

class _SovereignRootState extends State<SovereignRoot> {
  late final AppState _state = AppState(client);

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SovereignApp(state: _state);
}
