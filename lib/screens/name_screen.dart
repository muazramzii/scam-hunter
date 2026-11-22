import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/tokens.dart';
import 'main_shell.dart';

class NameScreen extends StatefulWidget {
  const NameScreen({super.key});

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  late final TextEditingController _ctrl = TextEditingController(text: context.appRead.name);

  void _finish({required bool keepName}) {
    final app = context.appRead;
    if (keepName) app.setName(_ctrl.text);
    app.completeOnboarding();
    Navigator.of(context).pushAndRemoveUntil(appRoute(context, const MainShell()), (_) => false);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          TextButton(onPressed: () => _finish(keepName: false), child: Text(s.skip)),
          const SizedBox(width: Sp.s),
        ],
      ),
      body: ListView(
        children: [
          LargeTitle(s.nameTitle, subtitle: s.nameHint),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
            child: TextField(
              controller: _ctrl,
              maxLength: 16,
              autofocus: true,
              style: T.body,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _finish(keepName: true),
              decoration: InputDecoration(hintText: s.nameLabel),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: BottomActions(
          children: [PrimaryButton(label: s.startPlaying, onPressed: () => _finish(keepName: true))],
        ),
      ),
    );
  }
}
