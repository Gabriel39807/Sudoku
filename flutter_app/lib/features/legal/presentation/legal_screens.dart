import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../l10n/catalog/catalog.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/candy.dart';
import '../domain/legal_documents.dart';
import '../domain/legal_info.dart';
import '../domain/prize_odds.dart';

/// One legal text, readable on any screen.
class LegalDocumentScreen extends StatelessWidget {
  final String banner;
  final LegalDocument document;

  const LegalDocumentScreen({super.key, required this.banner, required this.document});

  @override
  Widget build(BuildContext context) => _LegalPage(
        banner: banner,
        children: [
          _Heading(document.title),
          Text(LegalInfo.effectiveText,
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          for (final section in document.sections)
            _Block(title: section.title, child: SelectableText(section.body, style: _body)),
        ],
      );
}

/// The odds of everything the game gives at random.
class OddsScreen extends StatelessWidget {
  const OddsScreen({super.key});

  @override
  Widget build(BuildContext context) => _LegalPage(
        banner: tr('PROBABILIDADES'),
        children: [
          _Block(
            title: tr('Ruleta'),
            child: Column(children: [for (final odd in wheelOdds()) _OddRow(odd.prize, odd.percent)]),
          ),
          for (final chest in chestOdds())
            _Block(
              title: chest.chest,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(trf('Probabilidad de traer un cosmético: {chance} %. Si trae uno, es:', {'chance': chest.chance}), style: _body),
                  for (final odd in chest.rarities) _OddRow(odd.prize, odd.percent),
                ],
              ),
            ),
          _Block(
            title: tr('Garantía'),
            child: Text(
              tr('Después de 10 cofres con posibilidad de cosmético sin uno Épico o mejor, el siguiente trae un '
                  'Épico seguro. El minicofre no trae cosméticos.'),
              style: _body,
            ),
          ),
        ],
      );
}

/// 12,5 % in Spanish and Portuguese, 12.5 % in English.
String _percentText(double percent) {
  final text = percent.toStringAsFixed(1);
  return '${currentL10n.localeName == 'en' ? text : text.replaceAll('.', ',')} %';
}

const _body = TextStyle(color: Colors.white, fontSize: 15, height: 1.45);

class _LegalPage extends StatelessWidget {
  final String banner;
  final List<Widget> children;

  const _LegalPage({required this.banner, required this.children});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => Navigator.of(context).maybePop()),
          title: CandyBanner(banner, color: CandyColors.blue, fontSize: 18),
          centerTitle: true,
        ),
        // Expanded so a short page never leaves bare screen under it.
        body: CandySheet(
          child: SizedBox.expand(
            child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final child in children)
                      Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
                  ],
                ),
              ),
            ),
          ),
          ),
        ),
      );
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
            fontFamily: CandyFonts.display, fontSize: 24, color: Colors.white, shadows: candyTextShadow),
      );
}

class _Block extends StatelessWidget {
  final String title;
  final Widget child;
  const _Block({required this.title, required this.child});

  @override
  Widget build(BuildContext context) => CandyPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title,
                style: TextStyle(fontFamily: CandyFonts.display, fontSize: 17, color: CandyColors.gold)),
            const SizedBox(height: 6),
            child,
          ],
        ),
      );
}

class _OddRow extends StatelessWidget {
  final String prize;
  final double percent;
  const _OddRow(this.prize, this.percent);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(child: Text(prize, style: _body)),
            Text(_percentText(percent), style: _body),
          ],
        ),
      );
}

/// Every font and library the game ships with, each with its license.
class LicensesScreen extends StatefulWidget {
  const LicensesScreen({super.key});

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  late final Future<Map<String, List<String>>> _packages = _load();

  static Future<Map<String, List<String>>> _load() async {
    final byPackage = <String, List<String>>{};
    await for (final entry in LicenseRegistry.licenses) {
      final text = entry.paragraphs.map((p) => p.text).join('\n\n');
      for (final package in entry.packages) {
        byPackage.putIfAbsent(package, () => []).add(text);
      }
    }
    final names = byPackage.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return {for (final name in names) name: byPackage[name]!};
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _packages,
        builder: (context, snapshot) => _LegalPage(
          banner: tr('LICENCIAS'),
          children: [
            const _Heading('${LegalInfo.appName} ${LegalInfo.version}'),
            Text(tr('Estas fuentes y bibliotecas hacen posible el juego.'),
                textAlign: TextAlign.center, style: _body),
            if (!snapshot.hasData) const Center(child: CircularProgressIndicator()),
            for (final MapEntry(key: name, value: texts) in (snapshot.data ?? {}).entries)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => _LicenseText(name, texts))),
                child: CandyPanel(
                  child: Row(
                    children: [
                      const Icon(Icons.description_rounded, color: CandyColors.gold),
                      const SizedBox(width: 12),
                      Expanded(child: Text(name, style: _body)),
                      Text('${texts.length}', style: _body),
                      const Icon(Icons.chevron_right_rounded, color: Colors.white),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
}

class _LicenseText extends StatelessWidget {
  final String package;
  final List<String> texts;
  const _LicenseText(this.package, this.texts);

  @override
  Widget build(BuildContext context) => _LegalPage(
        banner: tr('LICENCIAS'),
        children: [
          _Heading(package),
          for (final text in texts) CandyPanel(child: SelectableText(text, style: _body)),
        ],
      );
}
