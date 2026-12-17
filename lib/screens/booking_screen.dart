import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../data/demo_data.dart';
import '../models/repair_shop.dart';
import '../models/service_item.dart';
import '../models/vehicle.dart';
import '../services/booking_service.dart';
import '../services/repair_service.dart';
import '../theme/app_colors.dart';
import '../utils/validators.dart';

/// Цаг захиалгын wizard: газар → автомашин → үйлчилгээ → өдөр/цаг → утас/тайлбар → баталгаажуулалт.
/// Backend байхгүй тул local demo байдлаар хадгална.
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, this.extra});

  /// {'shopId':..., 'serviceId':..., 'partId':...}
  final Map<String, dynamic>? extra;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const _timeSlots = ['09:00', '10:30', '12:00', '14:00', '15:30', '17:00'];

  int _step = 0;
  RepairShop? _shop;
  Vehicle? _vehicle;
  ServiceItem? _service;
  DateTime? _date;
  String? _time;
  final _phone = TextEditingController();
  final _note = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _photoPath;
  bool _pickingPhoto = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.extra ?? const {};
    final shopId = ex['shopId'] as String?;
    if (shopId != null) _shop = DemoData.shopById(shopId);
    final serviceId = ex['serviceId'] as String?;
    if (serviceId != null) _service = DemoData.serviceById(serviceId);
    if (_service == null && _shop != null && _shop!.serviceIds.isNotEmpty) {
      _service = DemoData.serviceById(_shop!.serviceIds.first);
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _canNext {
    switch (_step) {
      case 0:
        return _shop != null && _vehicle != null && _service != null;
      case 1:
        return _date != null && _time != null;
      case 2:
        return _phone.text.trim().isNotEmpty;
      default:
        return true;
    }
  }

  Future<void> _pickVehicle() async {
    final picked = await showModalBottomSheet<Vehicle>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (_, controller) => ListView(
          controller: controller,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Автомашин сонгох',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            for (final v in DemoData.vehicles)
              ListTile(
                leading: const Icon(Icons.directions_car_outlined),
                title: Text(v.label),
                onTap: () => Navigator.pop(ctx, v),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _vehicle = picked);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      helpText: 'Засварын өдрөө сонгоно уу',
    );
    if (picked != null) setState(() => _date = picked);
  }

  String _dateLabel(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickPhoto() async {
    setState(() => _pickingPhoto = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        setState(() => _photoPath = picked.path);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Зураг сонгох боломжгүй боллоо')),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final booking = BookingService.create(
      shopId: _shop!.id,
      shopName: _shop!.name,
      vehicle: _vehicle,
      service: _service!,
      dateLabel: _dateLabel(_date!),
      timeLabel: _time!,
      phone: _phone.text.trim(),
      note: _note.text.trim(),
      photoPath: _photoPath,
    );
    context.pushReplacement('/booking/confirm', extra: booking);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Цаг захиалах')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: i <= _step ? AppColors.primaryBlue : AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  if (i < 2) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: switch (_step) {
                  0 => _buildStep1(),
                  1 => _buildStep2(),
                  _ => _buildStep3(),
                },
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _step--),
                        child: const Text('Буцах'),
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _canNext || _step == 2
                          ? () {
                              if (_step < 2) {
                                setState(() => _step++);
                              } else {
                                _submit();
                              }
                            }
                          : null,
                      child: Text(_step == 2 ? 'Баталгаажуулах' : 'Дараах'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStep1() {
    final shops = RepairService.allShops();
    return [
      const _StepTitle('1. Засварын газар'),
      if (_shop != null)
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.storefront,
              color: AppColors.primaryBlue,
            ),
            title: Text(_shop!.name),
            subtitle: Text(_shop!.address),
            trailing: TextButton(
              onPressed: _shop == null
                  ? null
                  : () => setState(() => _shop = null),
              child: const Text('Солих'),
            ),
          ),
        )
      else
        ...shops.map(
          (s) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: Text(s.name, style: const TextStyle(fontSize: 14)),
              subtitle: Text('${s.district} · ${s.rating}★', style: const TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.chevron_right, size: 18),
              onTap: () => setState(() => _shop = s),
            ),
          ),
        ),
      const SizedBox(height: 16),
      const _StepTitle('2. Автомашин'),
      if (_vehicle != null)
        Card(
          child: ListTile(
            leading: const Icon(Icons.directions_car_outlined),
            title: Text(_vehicle!.label),
            trailing: TextButton(
              onPressed: () => setState(() => _vehicle = null),
              child: const Text('Солих'),
            ),
          ),
        )
      else
        OutlinedButton.icon(
          onPressed: _pickVehicle,
          icon: const Icon(Icons.add),
          label: const Text('Автомашин сонгох'),
        ),
      const SizedBox(height: 16),
      const _StepTitle('3. Засварын төрөл'),
      if (_service != null)
        Card(
          child: ListTile(
            leading: const Icon(Icons.build_outlined),
            title: Text(_service!.name),
            subtitle: Text(_service!.priceLabel),
            trailing: TextButton(
              onPressed: () => setState(() => _service = null),
              child: const Text('Солих'),
            ),
          ),
        )
      else
        ...DemoData.services.map(
          (s) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.build_outlined, size: 20),
              title: Text(s.name, style: const TextStyle(fontSize: 14)),
              subtitle: Text(s.priceLabel, style: const TextStyle(fontSize: 12)),
              onTap: () => setState(() => _service = s),
            ),
          ),
        ),
      if (_vehicle == null && _step == 0)
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text(
            'Автомашинаа манай профайлд нэмэх эсвэл эндээс сонгоно уу.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
    ];
  }

  List<Widget> _buildStep2() {
    return [
      const _StepTitle('4. Өдөр сонгох'),
      OutlinedButton.icon(
        onPressed: _pickDate,
        icon: const Icon(Icons.calendar_today, size: 18),
        label: Text(
          _date == null ? 'Огноо сонгох' : _dateLabel(_date!),
        ),
      ),
      const SizedBox(height: 20),
      const _StepTitle('5. Цаг сонгох'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final t in _timeSlots)
            ChoiceChip(
              label: Text(t),
              selected: _time == t,
              onSelected: (_) => setState(() => _time = t),
            ),
        ],
      ),
      const SizedBox(height: 20),
      const _StepTitle('6. Утасны дугаар'),
      TextFormField(
        controller: _phone,
        keyboardType: TextInputType.phone,
        validator: validatePhone,
        decoration: const InputDecoration(
          labelText: 'Утасны дугаар',
          hintText: '99112233',
          prefixIcon: Icon(Icons.phone_outlined),
        ),
      ),
    ];
  }

  List<Widget> _buildStep3() {
    return [
      const _StepTitle('Баталгаажуулах'),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              _row('Засварын газар', _shop!.name),
              _row('Автомашин', _vehicle!.label),
              _row('Үйлчилгээ', _service!.name),
              _row('Огноо', _dateLabel(_date!)),
              _row('Цаг', _time!),
              _row('Утас', _phone.text),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _note,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'Засварын асуудлаа тайлбарлах',
          hintText: 'Жишээ: 80,000 км travelled, толгойн чимээ...',
        ),
      ),
      const SizedBox(height: 12),
      _PhotoAttach(
        photoPath: _photoPath,
        picking: _pickingPhoto,
        onPick: _pickPhoto,
        onRemove: () => setState(() => _photoPath = null),
      ),
      const SizedBox(height: 12),
    ];
  }

  Widget _row(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            k,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            v,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _StepTitle extends StatelessWidget {
  const _StepTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
    ),
  );
}

class _PhotoAttach extends StatelessWidget {
  const _PhotoAttach({
    required this.photoPath,
    required this.picking,
    required this.onPick,
    required this.onRemove,
  });

  final String? photoPath;
  final bool picking;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Зураг хавсаргах (заавал биш)',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (photoPath != null)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(photoPath!),
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.close, size: 16, color: Colors.white),
                    onPressed: onRemove,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          )
        else
          OutlinedButton.icon(
            onPressed: picking ? null : onPick,
            icon: picking
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_photo_alternate_outlined),
            label: Text(picking ? 'Сонгож байна...' : 'Зураг сонгох'),
          ),
      ],
    );
  }
}
