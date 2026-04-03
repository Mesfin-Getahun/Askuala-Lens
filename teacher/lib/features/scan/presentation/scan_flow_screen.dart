import 'package:flutter/material.dart';

enum ScanStep { context, camera, processing, review }

class ScanFlowScreen extends StatefulWidget {
  const ScanFlowScreen({super.key});

  @override
  State<ScanFlowScreen> createState() => _ScanFlowScreenState();
}

class _ScanFlowScreenState extends State<ScanFlowScreen> {
  ScanStep _currentStep = ScanStep.context;
  String _selectedClass = 'Grade 7';
  String _selectedSection = 'A';
  String _assessmentType = 'Quiz';
  bool _batchMode = true;
  bool _flashEnabled = false;
  double _score = 78;
  final TextEditingController _feedbackController = TextEditingController(
    text:
        'Good structure and steady progress. Revise question 4 and watch unit conversions in the final section.',
  );

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _goToStep(ScanStep step) {
    setState(() {
      _currentStep = step;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Scan Papers', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Move from setup to review in one guided workflow.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          _StepProgressHeader(currentStep: _currentStep),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: switch (_currentStep) {
              ScanStep.context => _ContextSelectionView(
                key: const ValueKey('context-step'),
                selectedClass: _selectedClass,
                selectedSection: _selectedSection,
                assessmentType: _assessmentType,
                onClassChanged: (value) =>
                    setState(() => _selectedClass = value),
                onSectionChanged: (value) =>
                    setState(() => _selectedSection = value),
                onAssessmentTypeChanged: (value) =>
                    setState(() => _assessmentType = value),
                onStartScanning: () => _goToStep(ScanStep.camera),
              ),
              ScanStep.camera => _CameraScanView(
                key: const ValueKey('camera-step'),
                selectedClass: _selectedClass,
                selectedSection: _selectedSection,
                assessmentType: _assessmentType,
                batchMode: _batchMode,
                flashEnabled: _flashEnabled,
                onBack: () => _goToStep(ScanStep.context),
                onBatchModeChanged: (value) =>
                    setState(() => _batchMode = value),
                onFlashChanged: (value) =>
                    setState(() => _flashEnabled = value),
                onCapture: () => _goToStep(ScanStep.processing),
              ),
              ScanStep.processing => _ProcessingView(
                key: const ValueKey('processing-step'),
                onContinue: () => _goToStep(ScanStep.review),
              ),
              ScanStep.review => _ReviewResultView(
                key: const ValueKey('review-step'),
                score: _score,
                feedbackController: _feedbackController,
                onScoreChanged: (value) => setState(() => _score = value),
                onEditScore: () => _showEditScoreSheet(context),
                onSave: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Result saved successfully.')),
                  );
                },
                onNextScan: () => _goToStep(ScanStep.camera),
              ),
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showEditScoreSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit Score',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${_score.round()} / 100',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Slider(
                    min: 0,
                    max: 100,
                    value: _score,
                    onChanged: (value) {
                      setSheetState(() => _score = value);
                      setState(() => _score = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Apply Score'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StepProgressHeader extends StatelessWidget {
  const _StepProgressHeader({required this.currentStep});

  final ScanStep currentStep;

  @override
  Widget build(BuildContext context) {
    const items = [
      ('Setup', ScanStep.context),
      ('Camera', ScanStep.camera),
      ('Processing', ScanStep.processing),
      ('Review', ScanStep.review),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: items
              .map(
                (item) => Expanded(
                  child: Row(
                    children: [
                      _StepBadge(
                        label: item.$1,
                        isActive: currentStep == item.$2,
                        isComplete: currentStep.index > item.$2.index,
                      ),
                      if (item != items.last)
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Divider(thickness: 1.2),
                          ),
                        ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge({
    required this.label,
    required this.isActive,
    required this.isComplete,
  });

  final String label;
  final bool isActive;
  final bool isComplete;

  @override
  Widget build(BuildContext context) {
    final color = isComplete || isActive
        ? const Color(0xFF0F766E)
        : const Color(0xFF94A3B8);

    return Column(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(
            isComplete ? Icons.check : Icons.circle,
            size: isComplete ? 18 : 10,
            color: color,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ContextSelectionView extends StatelessWidget {
  const _ContextSelectionView({
    super.key,
    required this.selectedClass,
    required this.selectedSection,
    required this.assessmentType,
    required this.onClassChanged,
    required this.onSectionChanged,
    required this.onAssessmentTypeChanged,
    required this.onStartScanning,
  });

  final String selectedClass;
  final String selectedSection;
  final String assessmentType;
  final ValueChanged<String> onClassChanged;
  final ValueChanged<String> onSectionChanged;
  final ValueChanged<String> onAssessmentTypeChanged;
  final VoidCallback onStartScanning;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Context',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _DropdownField(
                    label: 'Class',
                    value: selectedClass,
                    items: const ['Grade 7', 'Grade 8', 'Grade 9', 'Grade 10'],
                    onChanged: onClassChanged,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DropdownField(
                    label: 'Section',
                    value: selectedSection,
                    items: const ['A', 'B', 'C'],
                    onChanged: onSectionChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Assessment Type',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: ['Quiz', 'Mid', 'Final', 'Assignment']
                  .map(
                    (type) => ChoiceChip(
                      label: Text(type),
                      selected: assessmentType == type,
                      onSelected: (_) => onAssessmentTypeChanged(type),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 22),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.key_outlined, color: Color(0xFF0F766E)),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Answer Key Selected',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 4),
                        Text('Mathematics Term 2 Marking Guide.pdf'),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text('Upload Key'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onStartScanning,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start Scanning'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraScanView extends StatelessWidget {
  const _CameraScanView({
    super.key,
    required this.selectedClass,
    required this.selectedSection,
    required this.assessmentType,
    required this.batchMode,
    required this.flashEnabled,
    required this.onBack,
    required this.onBatchModeChanged,
    required this.onFlashChanged,
    required this.onCapture,
  });

  final String selectedClass;
  final String selectedSection;
  final String assessmentType;
  final bool batchMode;
  final bool flashEnabled;
  final VoidCallback onBack;
  final ValueChanged<bool> onBatchModeChanged;
  final ValueChanged<bool> onFlashChanged;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$selectedClass $selectedSection',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(assessmentType),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back),
                  tooltip: 'Back',
                ),
              ],
            ),
            const SizedBox(height: 18),
            AspectRatio(
              aspectRatio: 3 / 4,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0F172A),
                      Color(0xFF1E293B),
                      Color(0xFF334155),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.fromBorderSide(
                              BorderSide(color: Color(0x99FFFFFF), width: 2),
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(24)),
                          ),
                        ),
                      ),
                    ),
                    const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.document_scanner,
                            color: Colors.white,
                            size: 54,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Camera Preview',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _ToggleTile(
                    title: 'Batch Mode',
                    value: batchMode,
                    icon: Icons.layers_outlined,
                    onChanged: onBatchModeChanged,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ToggleTile(
                    title: 'Flash',
                    value: flashEnabled,
                    icon: Icons.flash_on_outlined,
                    onChanged: onFlashChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onCapture,
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Capture Paper'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProcessingView extends StatelessWidget {
  const _ProcessingView({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(
              'Analyzing paper...',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              'Matching answers, checking the key, and generating feedback.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.image_outlined,
                      size: 42,
                      color: Color(0xFF64748B),
                    ),
                    SizedBox(height: 10),
                    Text('Optional preview thumbnail'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onContinue,
                child: const Text('View Result'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewResultView extends StatelessWidget {
  const _ReviewResultView({
    super.key,
    required this.score,
    required this.feedbackController,
    required this.onScoreChanged,
    required this.onEditScore,
    required this.onSave,
    required this.onNextScan,
  });

  final double score;
  final TextEditingController feedbackController;
  final ValueChanged<double> onScoreChanged;
  final VoidCallback onEditScore;
  final VoidCallback onSave;
  final VoidCallback onNextScan;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Review Result',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(0xFFDBEAFE),
                    child: Icon(Icons.person, color: Color(0xFF1D4ED8)),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Student Info',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 4),
                        Text('Amina Hassan - Admission No. 2031 - Grade 7A'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Score Display',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${score.round()} / 100',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFF0F766E),
                    ),
                  ),
                  Slider(
                    min: 0,
                    max: 100,
                    value: score,
                    onChanged: onScoreChanged,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: feedbackController,
              minLines: 4,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Feedback Box',
                hintText: 'Editable AI comment',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              height: 190,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Stack(
                children: [
                  Center(
                    child: Text(
                      'Annotated Image Preview',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Positioned(
                    top: 28,
                    right: 42,
                    child: _MistakeMarker(label: 'Q4'),
                  ),
                  Positioned(
                    bottom: 32,
                    left: 36,
                    child: _MistakeMarker(label: 'Units'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onEditScore,
                    child: const Text('Edit Score'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: onSave,
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: onNextScan,
                child: const Text('Next Scan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
      items: items
          .map(
            (item) => DropdownMenuItem<String>(value: item, child: Text(item)),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final IconData icon;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF0F766E)),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _MistakeMarker extends StatelessWidget {
  const _MistakeMarker({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFDC2626),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
