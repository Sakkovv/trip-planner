import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trips_notifier.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.initialTrip});
  final Trip? initialTrip;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _countryCtrl;
  late final TextEditingController _codeCtrl;
  late final TextEditingController _budgetCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _startCtrl;
  late final TextEditingController _endCtrl;

  late DateTime _startDate;
  late DateTime _endDate;
  late String _status;
  late int _rating;
  bool _isDirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final t = widget.initialTrip;
    _countryCtrl = TextEditingController(text: t?.countryName ?? '');
    _codeCtrl = TextEditingController(text: t?.countryCode ?? 'KZ');
    _budgetCtrl = TextEditingController(
      text: t != null ? '${t.budget}' : '1000',
    );
    _notesCtrl = TextEditingController(text: t?.notes ?? '');
    _startDate = t?.startDate ?? DateTime.now().add(const Duration(days: 7));
    _endDate = t?.endDate ?? DateTime.now().add(const Duration(days: 12));
    _startCtrl = TextEditingController(text: _fmt(_startDate));
    _endCtrl = TextEditingController(text: _fmt(_endDate));
    _status = t?.status ?? 'planned';
    _rating = t?.rating ?? 5;
  }

  String _fmt(DateTime d) => d.toIso8601String().split('T').first;

  @override
  void dispose() {
    _countryCtrl.dispose();
    _codeCtrl.dispose();
    _budgetCtrl.dispose();
    _notesCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked == null) return;
    setState(() {
      _isDirty = true;
      if (isStart) {
        _startDate = picked;
        _startCtrl.text = _fmt(picked);
      } else {
        _endDate = picked;
        _endCtrl.text = _fmt(picked);
      }
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      final trip = Trip(
        id: widget.initialTrip?.id ?? '',
        countryName: _countryCtrl.text.trim(),
        countryCode: _codeCtrl.text.trim().toUpperCase(),
        startDate: _startDate,
        endDate: _endDate,
        budget: double.parse(_budgetCtrl.text.trim()),
        notes: _notesCtrl.text.trim(),
        rating: _rating,
        status: _status,
      );
      final saved = await context.read<TripsNotifier>().saveTrip(trip);
      if (!mounted) return;
      _isDirty = false;
      Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка сохранения: ${e.message}')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Выйти без сохранения?'),
        content: const Text('Несохраненные изменения будут потеряны.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Остаться'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDirty || _isSaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.initialTrip?.id.isNotEmpty == true
                ? 'Edit Trip'
                : 'New Trip',
          ),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildTextFields(),
              const SizedBox(height: 12),
              _buildDropdowns(),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFields() {
    return Column(
      children: [
        TextFormField(
          controller: _countryCtrl,
          textInputAction: TextInputAction.next,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          decoration: const InputDecoration(labelText: 'Направление / Страна'),
          onChanged: (_) => _isDirty = true,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Укажите страну' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _budgetCtrl,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Бюджет (USD)'),
          onChanged: (_) => _isDirty = true,
          validator: (v) =>
              (double.tryParse(v ?? '') == null) ? 'Введите число' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _startCtrl,
          readOnly: true,
          decoration: const InputDecoration(
            labelText: 'Дата начала',
            suffixIcon: Icon(Icons.calendar_today),
          ),
          onTap: () => _pickDate(true),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _endCtrl,
          readOnly: true,
          decoration: const InputDecoration(
            labelText: 'Дата окончания',
            suffixIcon: Icon(Icons.calendar_today),
          ),
          onTap: () => _pickDate(false),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _notesCtrl,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(labelText: 'Заметки'),
          onChanged: (_) => _isDirty = true,
        ),
      ],
    );
  }

  Widget _buildDropdowns() {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Статус'),
            items: const [
              DropdownMenuItem(value: 'planned', child: Text('Planned')),
              DropdownMenuItem(value: 'booked', child: Text('Booked')),
              DropdownMenuItem(value: 'completed', child: Text('Completed')),
            ],
            onChanged: (v) => setState(() {
              _isDirty = true;
              _status = v ?? 'planned';
            }),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<int>(
            initialValue: _rating,
            decoration: const InputDecoration(labelText: 'Рейтинг'),
            items: [1, 2, 3, 4, 5]
                .map((r) => DropdownMenuItem(value: r, child: Text('$r ★')))
                .toList(),
            onChanged: (v) => setState(() {
              _isDirty = true;
              _rating = v ?? 5;
            }),
          ),
        ),
      ],
    );
  }
}
