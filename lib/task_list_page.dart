import 'package:flutter/material.dart';

import 'add_task_page.dart';
import 'page_layout.dart';
import 'task.dart';
import 'theme.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({required this.showExamples, super.key});

  final bool showExamples;

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  late final _tasks = widget.showExamples ? exampleTasks() : <Task>[];

  Future<void> _addTask() async {
    final task = await Navigator.of(context)
        .push<Task>(MaterialPageRoute(builder: (_) => const AddTaskPage()));
    if (task == null || !mounted) return;

    setState(() => _tasks.insert(0, task));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('کار جدید ثبت شد.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return Scaffold(
      body: PageColumn(
        children: [
          const _Brand(),
          const SizedBox(height: 21),
          Text('فهرست کارها', style: styles.headlineLarge),
          const SizedBox(height: 16),
          _Progress(
            total: _tasks.length,
            done: _tasks.where((task) => task.isDone).length,
          ),
          const SizedBox(height: 24),
          Text('کارهای من', style: styles.titleLarge),
          const SizedBox(height: 12),
          if (_tasks.isEmpty)
            const _EmptyState()
          else
            for (final task in _tasks) ...[
              _TaskCard(
                task: task,
                onChanged: (done) => setState(() => task.isDone = done),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
      bottomNavigationBar: PageAction(
        child: FilledButton.icon(
          onPressed: _addTask,
          icon: const Icon(Icons.add_rounded),
          label: const Text('افزودن کار'),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox.square(
          dimension: 36,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: mint,
              borderRadius: BorderRadius.all(Radius.circular(11)),
            ),
            child: Icon(Icons.checklist_rounded, color: forest, size: 23),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          'روزمره',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: forest),
        ),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.total, required this.done});

  final int total;
  final int done;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final l10n = MaterialLocalizations.of(context);
    final progress =
        '${l10n.formatDecimal(done)} از ${l10n.formatDecimal(total)} انجام شده';

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: forest,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'پیشرفت کارها',
              style: styles.titleMedium?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 5),
            Text(
              progress,
              style: styles.bodyMedium?.copyWith(
                color: const Color(0xFFD9E9DD),
              ),
            ),
            const SizedBox(height: 14),
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 6,
                borderRadius: BorderRadius.circular(8),
                trackGap: 0,
                stopIndicatorColor: Colors.transparent,
                backgroundColor: const Color(0xFF406D5D),
                color: const Color(0xFFC9E881),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onChanged});

  final Task task;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final date = task.dueDate;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: task.isDone ? const Color(0xFFF0F4ED) : Colors.white,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MergeSemantics(
              child: Semantics(
                label: task.title,
                child: Checkbox(
                  value: task.isDone,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  side: const BorderSide(color: muted, width: 1.5),
                  onChanged: (value) => onChanged(value ?? false),
                ),
              ),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: styles.titleMedium?.copyWith(
                      decoration: task.isDone
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      task.description,
                      style: styles.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _TaskBadge(task: task),
                      if (date != null)
                        Text(
                          MaterialLocalizations.of(context)
                              .formatShortMonthDay(date),
                          style: styles.bodySmall?.copyWith(color: muted),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskBadge extends StatelessWidget {
  const _TaskBadge({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final (text, foreground, background) = task.isDone
        ? ('انجام شده', forest, mint)
        : switch (task.priority) {
            Priority.low => ('اولویت کم', forest, mint),
            Priority.medium => (
              'اولویت متوسط',
              const Color(0xFF6C4A18),
              const Color(0xFFF8ECCE),
            ),
            Priority.high => (
              'اولویت زیاد',
              const Color(0xFF873B29),
              const Color(0xFFFBE7DE),
            ),
          };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: foreground),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 29),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: mint,
              child: Icon(Icons.inbox_outlined, color: forest, size: 28),
            ),
            const SizedBox(height: 15),
            Text(
              'هنوز کاری ثبت نشده',
              style: styles.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'برای شروع، اولین کار خود را اضافه کنید.',
              style: styles.bodyMedium?.copyWith(color: muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
