import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../models/maintenance_model.dart';
import '../providers/transformer_provider.dart';
import '../theme/app_theme.dart';

class MaintenanceWorkflowSheet extends StatefulWidget {
  final String transformerId;
  final String defaultIssue;
  final MaintenancePriority defaultPriority;
  final bool isOilReplenishment;

  const MaintenanceWorkflowSheet({
    super.key,
    required this.transformerId,
    required this.defaultIssue,
    this.defaultPriority = MaintenancePriority.high,
    this.isOilReplenishment = false,
  });

  static Future<void> show(
    BuildContext context, {
    required String transformerId,
    required String defaultIssue,
    MaintenancePriority defaultPriority = MaintenancePriority.high,
    bool isOilReplenishment = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => MaintenanceWorkflowSheet(
        transformerId: transformerId,
        defaultIssue: defaultIssue,
        defaultPriority: defaultPriority,
        isOilReplenishment: isOilReplenishment,
      ),
    );
  }

  @override
  State<MaintenanceWorkflowSheet> createState() =>
      _MaintenanceWorkflowSheetState();
}

class _MaintenanceWorkflowSheetState extends State<MaintenanceWorkflowSheet> {
  late final TextEditingController _issueController;
  late final TextEditingController _remarksController;
  late MaintenancePriority _priority;
  late String _selectedEngineer;
  late bool _isOilReplenishment;

  @override
  void initState() {
    super.initState();
    _issueController = TextEditingController(text: widget.defaultIssue);
    _remarksController = TextEditingController();
    _priority = widget.defaultPriority;
    _selectedEngineer = AppConstants.engineers.first;
    _isOilReplenishment = widget.isOilReplenishment;
  }

  @override
  void dispose() {
    _issueController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(22, 20, 22, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.softSurfaceColor(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    LucideIcons.wrench,
                    color: AppColors.primaryInk(context),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Create Inspection Task (${widget.transformerId})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(LucideIcons.x, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Issue Description',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _issueController,
              maxLines: 2,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.softSurfaceColor(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.borderColor(context)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Assign Responsible Engineer',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedEngineer,
              dropdownColor: AppColors.cardColor(context),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.softSurfaceColor(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.borderColor(context)),
                ),
              ),
              items: AppConstants.engineers
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(
                        e,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedEngineer = val);
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Priority',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: MaintenancePriority.values.map((p) {
                final selected = p == _priority;
                return ChoiceChip(
                  label: Text(p.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _priority = p),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Text(
              'Inspection Remarks (Optional)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _remarksController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Add initial field instructions or notes...',
                filled: true,
                fillColor: AppColors.softSurfaceColor(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.borderColor(context)),
                ),
              ),
            ),
            if (widget.transformerId == 'TR-004' || _isOilReplenishment) ...[
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Include Oil Inspection & Replenishment Workflow',
                  style: TextStyle(fontSize: 13),
                ),
                subtitle: const Text(
                  'Simulated completion restores oil reading to 85%',
                  style: TextStyle(fontSize: 11.5),
                ),
                value: _isOilReplenishment,
                onChanged: (v) => setState(() => _isOilReplenishment = v),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  final issue = _issueController.text.trim();
                  if (issue.isEmpty) return;
                  final task = context
                      .read<TransformerProvider>()
                      .createMaintenanceTask(
                        transformerId: widget.transformerId,
                        issue: issue,
                        priority: _priority,
                        assignedEngineer: _selectedEngineer,
                        remarks: _remarksController.text.trim(),
                        isOilReplenishment: _isOilReplenishment,
                      );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Created ${task.id} for ${task.transformerId}',
                      ),
                    ),
                  );
                },
                icon: const Icon(LucideIcons.clipboardCheck, size: 17),
                label: const Text('Create Inspection Task'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryInk(context),
                  foregroundColor:
                      Theme.of(context).brightness == Brightness.dark
                          ? AppColors.background
                          : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
