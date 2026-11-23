import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/tokens.dart';

const appVersion = '1.0.0';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.xxxl),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, Sp.l),
            child: Align(alignment: Alignment.centerLeft, child: BrandMark(size: 56)),
          ),
          LargeTitle(
            s.appName,
            subtitle: s.version(appVersion),
            padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.l),
          ),
          Padding(padding: const EdgeInsets.symmetric(horizontal: Sp.gutter), child: Text(s.aboutBody, style: T.body)),
          SectionHeading(s.privacyTitle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
            child: Text(s.privacyNote, style: T.body),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.xl, Sp.gutter, Sp.xl),
            child: Text(s.disclaimer, style: T.callout),
          ),
          GroupedSection(
            children: [
              GroupedRow(
                title: s.licences,
                onTap:
                    () => showLicensePage(
                      context: context,
                      applicationName: s.appName,
                      applicationVersion: appVersion,
                      applicationIcon: const Padding(padding: EdgeInsets.all(Sp.l), child: BrandMark(size: 48)),
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
