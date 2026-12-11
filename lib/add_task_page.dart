import 'package:flutter/material.dart';

import 'page_layout.dart';
import 'task.dart';
import 'theme.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  Priority _priority = Priority.medium;
  DateTime? _dueDate;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 5, 12, 31),
      helpText: 'انتخاب تاریخ انجام',
    );
    if (!mounted || selected == null) return;
    setState(() => _dueDate = selected);
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(
      Task(
        title: _title.text.trim(),
        description: _description.text.trim(),
        priority: _priority,
        dueDate: _dueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final date = _dueDate;
    final dateLabel = date == null
        ? 'انتخاب تاریخ'
        : MaterialLocalizations.of(context).formatMediumDate(date);
    return Scaffold(
      body: Form(
        key: _form,
        child: PageColumn(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton.outlined(
                tooltip: 'بازگشت',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const BackButtonIcon(),
                style: IconButton.styleFrom(
                  foregroundColor: forest,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: line),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 13),
            Text('کار جدید', style: styles.headlineLarge),
            const SizedBox(height: 23),
            const _FieldLabel('عنوان کار'),
            TextFormField(
              controller: _title,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'مثلاً مرور یادداشت‌های کارگاه',
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'عنوان کار را وارد کنید.'
                  : null,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
            const SizedBox(height: 19),
            const _FieldLabel('توضیحات (اختیاری)'),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'جزئیات کار را بنویسید.',
              ),
            ),
            const SizedBox(height: 19),
            const _FieldLabel('اولویت'),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final priority in Priority.values.reversed)
                  ChoiceChip(
                    label: Text(priority.label),
                    selected: priority == _priority,
                    onSelected: (_) => setState(() => _priority = priority),
                    selectedColor: mint,
                    backgroundColor: Colors.white,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                    side: BorderSide(
                      color: priority == _priority ? forest : line,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const _FieldLabel('تاریخ انجام (اختیاری)'),
            OutlinedButton(
              onPressed: _pickDate,
              style: OutlinedButton.styleFrom(
                foregroundColor: date == null ? muted : ink,
                backgroundColor: Colors.white,
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                side: const BorderSide(color: line),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text(dateLabel)),
                  const Icon(Icons.chevron_left_rounded, size: 20),
                ],
              ),
            ),
            if (date != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => setState(() => _dueDate = null),
                  child: const Text('برداشتن تاریخ'),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: PageAction(
        child: FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.check_rounded),
          label: const Text('ثبت کار'),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14),
      ),
    );
  }
}
