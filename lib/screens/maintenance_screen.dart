import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/maintenance_model.dart';
import '../providers/transformer_provider.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';
import '../widgets/demo_mode_banner.dart';
import '../widgets/maintenance_workflow_sheet.dart';
import '../widgets/status_badge.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  MaintenanceStatus _selectedTab = MaintenanceStatus.pending;

  Future<void> _showRemarksDialog(
    BuildContext context,
    MaintenanceTask task,
  ) async {
    final controller = TextEditingController(text: task.remarks);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Inspection Remarks (${task.id})'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter inspection observations or corrective notes...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && context.mounted) {
      context.read<TransformerProvider>().addTaskRemarks(task.id, result);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Updated remarks for ${task.id}')),
      );
    }
  }

  Future<void> _confirmComplete(
    BuildContext context,
    MaintenanceTask task,
  ) async {
    final remarksController = TextEditingController(text: task.remarks);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Complete Maintenance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.isOilReplenishment
                  ? 'Completing this simulated oil inspection & replenishment workflow will restore ${task.transformerId} oil level to 85%, recalculate health, and resolve the active low-oil alert.'
                  : 'Mark ${task.id} (${task.transformerId}) as completed?',
              style: const TextStyle(fontSize: 13.5, height: 1.4),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: remarksController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Completion Remarks',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(LucideIcons.checkCircle2, size: 16),
            label: const Text('Mark Completed'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.healthy,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );

    final finalRemarks = remarksController.text.trim();
    remarksController.dispose();

    if (confirmed == true && context.mounted) {
      context.read<TransformerProvider>().completeMaintenanceTask(
            task.id,
            remarks: finalRemarks,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            task.isOilReplenishment
                ? 'Maintenance completed. ${task.transformerId} oil restored to 85%.'
                : 'Maintenance task ${task.id} marked completed.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransformerProvider>();
    final pending = provider.pendingTasks;
    final inProgress = provider.inProgressTasks;
    final completed = provider.completedTasks;

    final displayed = switch (_selectedTab) {
      MaintenanceStatus.pending => pending,
      MaintenanceStatus.inProgress => inProgress,
      MaintenanceStatus.completed => completed,
    };

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Maintenance',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pending.length} pending • ${inProgress.length} in progress • ${completed.length} completed',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Row(
                  children: [
                    const DemoModeBadge(compact: true),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      onPressed: () => MaintenanceWorkflowSheet.show(
                        context,
                        transformerId: 'TR-004',
                        defaultIssue: 'Scheduled transformer inspection',
                        isOilReplenishment: true,
                      ),
                      tooltip: 'New Task',
                      icon: const Icon(LucideIcons.plus, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Section Selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<MaintenanceStatus>(
              segments: [
                ButtonSegment(
                  value: MaintenanceStatus.pending,
                  label: Text('Pending (${pending.length})'),
                ),
                ButtonSegment(
                  value: MaintenanceStatus.inProgress,
                  label: Text('Active (${inProgress.length})'),
                ),
                ButtonSegment(
                  value: MaintenanceStatus.completed,
                  label: Text('Done (${completed.length})'),
                ),
              ],
              selected: {_selectedTab},
              onSelectionChanged: (s) =>
                  setState(() => _selectedTab = s.first),
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: displayed.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          LucideIcons.clipboardCheck,
                          size: 40,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No ${_selectedTab.label.toLowerCase()} tasks',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: displayed.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = displayed[index];
                      final prioColor =
                          Formatters.priorityColor(task.priority);
                      final statusColor =
                          Formatters.maintenanceStatusColor(task.status);

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surface
                              : AppColors.lightSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? AppColors.border
                                : AppColors.lightBorder,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${task.id} • ${task.transformerId}',
                                  style: const TextStyle(
                                    color: AppColors.accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                StatusBadge(
                                  label: task.priority.label,
                                  color: prioColor,
                                  small: true,
                                ),
                                const SizedBox(width: 6),
                                StatusBadge(
                                  label: task.status.label,
                                  color: statusColor,
                                  small: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              task.issue,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              task.transformerName,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  LucideIcons.user,
                                  size: 13,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    task.assignedEngineer,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              task.completedDate != null
                                  ? 'Completed: ${Formatters.dateTimeShort(task.completedDate!)}'
                                  : 'Created: ${Formatters.dateTimeShort(task.createdDate)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontSize: 11.5),
                            ),
                            if (task.remarks.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.surfaceElevated
                                      : AppColors.lightBackground,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Remarks: ${task.remarks}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontSize: 12),
                                ),
                              ),
                            ],
                            if (task.status != MaintenanceStatus.completed) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (task.status == MaintenanceStatus.pending)
                                    FilledButton.icon(
                                      onPressed: () =>
                                          provider.startInspection(task.id),
                                      icon: const Icon(
                                        LucideIcons.play,
                                        size: 14,
                                      ),
                                      label: const Text('Start Inspection'),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.accent,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        _showRemarksDialog(context, task),
                                    icon: const Icon(
                                      LucideIcons.fileText,
                                      size: 14,
                                    ),
                                    label: const Text('Add Remarks'),
                                  ),
                                  FilledButton.icon(
                                    onPressed: () =>
                                        _confirmComplete(context, task),
                                    icon: const Icon(
                                      LucideIcons.checkCircle2,
                                      size: 14,
                                    ),
                                    label: const Text('Complete Maintenance'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.healthy,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
