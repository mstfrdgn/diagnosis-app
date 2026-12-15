import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The sections of the [HelpScreen], in page order. Passed via `extra` to
/// open the page scrolled to one of them.
enum HelpSection {
  gettingStarted('Getting started'),
  training('Training a model in Orange'),
  batchFile('Batch file format'),
  fillRanges('Filling value ranges from a data file'),
  sessionsAndLogs('Sessions and logs'),
  troubleshooting('Troubleshooting');

  const HelpSection(this.title);

  final String title;
}

/// Static help built into the app, so it works without an internet
/// connection. The wording follows README.md; the batch file rules follow
/// `BatchPredictionService`.
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key, this.initialSection});

  /// Section to scroll to once the page is laid out; `null` for the top.
  final HelpSection? initialSection;

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  /// Shared by the [Scrollbar] and the body it wraps; see the note in
  /// `home_screen.dart` for why the fallback controller will not do.
  final _scrollController = ScrollController();

  final _sectionKeys = {
    for (final section in HelpSection.values) section: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSection;
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(initial));
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(HelpSection section, {bool animate = false}) {
    final sectionContext = _sectionKeys[section]?.currentContext;
    if (sectionContext == null) return;
    Scrollable.ensureVisible(
      sectionContext,
      duration: animate ? const Duration(milliseconds: 300) : Duration.zero,
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: Scrollbar(
        controller: _scrollController,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: AppSpacing.page,
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppSpacing.narrowWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final section in HelpSection.values)
                        ActionChip(
                          label: Text(section.title),
                          onPressed: () => _scrollTo(section, animate: true),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  for (final section in HelpSection.values) ...[
                    _HelpCard(
                      key: _sectionKeys[section],
                      title: section.title,
                      children: _contentFor(section),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static List<Widget> _contentFor(HelpSection section) {
    switch (section) {
      case HelpSection.gettingStarted:
        return const [
          _Steps([
            'Click **Open model (.pkcls)** and select a classification model '
                'trained in Orange.',
            'Follow the configuration wizard: create groups, assign every '
                'variable to a group, and optionally set value ranges for '
                'the numeric variables – by hand or with **Fill from data '
                'file**. You can also add a description of the model.',
            'Enter the values and click **Predict** to see the predicted '
                'class and its probabilities. Empty fields count as unknown.',
            'Optionally add an expert evaluation: your own diagnosis and '
                'notes for the case.',
            'Click **New case** for an empty form, or **Edit this case** to '
                'return to the form with the current values.',
            'Previous predictions and batch runs are listed under '
                '**Sessions**.',
            'Rename a model with the pencil icon next to it on the home '
                'screen.',
            'Preferences such as the theme, the display of probabilities, '
                'and the expert evaluation can be changed under **Settings → '
                'Preferences**.',
          ]),
        ];
      case HelpSection.training:
        return const [
          _Bullets([
            'Build a workflow such as **File → Learner (e.g. Tree) → Save '
                'Model** and save the model as a `.pkcls` file.',
            '**Only classification models are supported.** If the target '
                'variable is numeric (for example *quality* in Wine Quality), '
                'Orange trains a regression model and the prediction fails. '
                'Place an **Edit Domain** widget between the data and the '
                'learner and set the type of the target variable to '
                '*Categorical*.',
            'If the classes have technical names (for example `0` and `1`), '
                'rename them with **Edit Domain** before training (for '
                'example to `Negative` and `Positive`).',
            'Data from the **Datasets** widget can be saved as CSV or Excel '
                'with the **Save Data** widget. You need such a file for '
                'batch prediction and for filling value ranges from a file.',
          ]),
        ];
      case HelpSection.batchFile:
        return const [
          _Paragraph(
            'Click **Batch predict from CSV** on the data entry screen and '
            'choose a file. Every row is predicted with the loaded model.',
          ),
          _Bullets([
            'File types: `.csv` (comma or semicolon separated, UTF-8 or '
                'Windows encoding) or `.xlsx` (only the first sheet is read). '
                'Older `.xls` files must be re-saved as `.xlsx`.',
            'The first row is the header. It must contain a column for every '
                'variable of the model, named exactly as in the form '
                '(upper and lower case matter).',
            'Every following row is one case. Empty rows are skipped.',
            'An empty cell is a missing value.',
            'Numbers use a dot as decimal separator (`37.5`). In a CSV '
                'separated by semicolons, a decimal comma (`37,5`) is also '
                'accepted. A cell that is not a number counts as missing.',
            'Categorical values must be written exactly as in the drop-down '
                'list of the form. A value the model does not know is not '
                'accepted: the row is reported as not predicted, or the value '
                'counts as missing.',
            'Extra columns are ignored for the prediction and copied to the '
                'result file.',
            'If a required column is missing, nothing is predicted and the '
                'missing columns are listed.',
          ]),
          _Paragraph(
            'The results are written to a new file '
            '`<model>_batch_<date and time>.csv` in the session log folder '
            '(see Sessions and logs) and listed under **Sessions**. It '
            'contains all columns of the input file, the predicted class '
            '(column `predicted_class`), one probability column per class '
            '(`prob_<class>`), and empty columns for the expert diagnosis '
            '(column `doctor_diagnosis`) and notes, which you can fill in '
            'later. Rows that could not be predicted have an empty '
            'prediction.',
          ),
        ];
      case HelpSection.fillRanges:
        return const [
          _Paragraph(
            'On the **Ranges** step of the configuration wizard, click **Fill '
            'from data file** and choose the `.csv` or `.xlsx` file the model '
            'was trained on. The file is read the same way as a batch file.',
          ),
          _Bullets([
            'For every numeric variable, the column with exactly the same '
                'name is used. Empty and non-numeric cells are ignored.',
            'The minimum is rounded down and the maximum rounded up to two '
                'decimals, so every value in the file stays within the range.',
            'Existing values are overwritten. You can still edit them '
                'afterwards.',
            'Categorical variables and other columns are ignored.',
            'A message shows how many variables were filled and lists those '
                'without a matching column or without numeric values. If no '
                'column matches, nothing is changed.',
          ]),
        ];
      case HelpSection.sessionsAndLogs:
        return const [
          _Bullets([
            '**Session logs:** every prediction, with the expert evaluation, '
                'is added to a CSV file per model in your Documents folder. '
                'Batch results are stored there as well. Open the folder '
                'under **Settings → Session logs → Open folder**, or review '
                'the entries under **Sessions**.',
            '**App logs:** `app.log` and `backend.log`, for troubleshooting. '
                'Windows: `%APPDATA%\\com.diagnostic\\diagnostic_app\\logs`. '
                'macOS: `~/Library/Application Support/'
                'com.diagnostic.diagnosticApp/logs`. Open the folder under '
                '**Settings → App logs → Open log folder**.',
          ]),
        ];
      case HelpSection.troubleshooting:
        return const [
          _Bullets([
            'If the application does not start, an error screen explains '
                'the likely cause.',
            'Click **Repair** first; it stops the backend and unpacks the '
                'application files again.',
            'If this does not help, click **Copy diagnostic report** and '
                'include it when reporting the problem.',
          ]),
        ];
    }
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _RichText(text),
      );
}

class _Bullets extends StatelessWidget {
  const _Bullets(this.items);

  final List<String> items;

  @override
  Widget build(BuildContext context) =>
      _ListItems(items: items, marker: (_) => '•');
}

class _Steps extends StatelessWidget {
  const _Steps(this.items);

  final List<String> items;

  @override
  Widget build(BuildContext context) =>
      _ListItems(items: items, marker: (index) => '${index + 1}.');
}

class _ListItems extends StatelessWidget {
  const _ListItems({required this.items, required this.marker});

  final List<String> items;
  final String Function(int index) marker;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 22, child: Text(marker(i), style: style)),
                  Expanded(child: _RichText(items[i])),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Renders a minimal markup: `**bold**`, `*italic*` and `` `code` ``.
class _RichText extends StatelessWidget {
  const _RichText(this.text);

  final String text;

  static final _pattern = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*|`(.+?)`');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.textTheme.bodyMedium?.copyWith(height: 1.45);
    final spans = <TextSpan>[];
    var last = 0;
    for (final match in _pattern.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start)));
      }
      if (match.group(1) != null) {
        spans.add(TextSpan(
          text: match.group(1),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ));
      } else if (match.group(2) != null) {
        spans.add(TextSpan(
          text: match.group(2),
          style: const TextStyle(fontStyle: FontStyle.italic),
        ));
      } else {
        spans.add(TextSpan(
          text: match.group(3),
          style: TextStyle(
            fontFamily: 'monospace',
            color: theme.colorScheme.primary,
          ),
        ));
      }
      last = match.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return SelectableText.rich(TextSpan(style: base, children: spans));
  }
}
