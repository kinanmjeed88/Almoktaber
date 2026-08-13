import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import "package:path_provider/path_provider.dart";
import "package:uuid/uuid.dart";

import "../../../core/models/photo_record.dart";

import "../../photo/data/photo_repository.dart";
import '../../../core/models/device.dart';
import '../../../core/services/form_validators.dart';
import '../../../core/services/maintenance_schedule_policy.dart';
import '../../../core/models/lab.dart';
import '../data/device_repository.dart';
import '../../../features/dashboard/analytics_screen.dart';
import '../../phone_directory/data/phone_directory_repository.dart';

class AddDeviceScreen extends ConsumerStatefulWidget {
  final Lab lab;
  final Device? device;

  const AddDeviceScreen({super.key, required this.lab, this.device});

  @override
  ConsumerState<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends ConsumerState<AddDeviceScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _quantityController = TextEditingController();
  final _phoneController = TextEditingController();
  final _materialCostController = TextEditingController();
  final _testsCountController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _creationDate = DateTime.now();
  DateTime _nextMaintenanceDate = MaintenanceSchedulePolicy()
      .nextMaintenanceAfter(DateTime.now());
  File? _selectedImage;
  PhotoRecord? _existingPhoto;
  bool _isSaving = false;
  int? _savedDeviceId;

  @override
  void initState() {
    super.initState();
    if (widget.device != null) {
      _nameController.text = widget.device!.name;
      _typeController.text = widget.device!.type;
      _quantityController.text = widget.device!.quantity.toString();
      _phoneController.text = widget.device!.phoneNumber;
      _materialCostController.text = widget.device!.materialCost.toString();
      _testsCountController.text = widget.device!.testsCount.toString();
      _notesController.text = widget.device!.notes ?? '';
      _creationDate = widget.device!.creationDate;
      _nextMaintenanceDate = widget.device!.nextMaintenanceDate;
    }

    _loadExistingPhoto();
  }

  Future<void> _loadExistingPhoto() async {
    if (widget.device != null) {
      final photos = await ref
          .read(photoRepositoryProvider)
          .getPhotosByDeviceId(widget.device!.id);
      if (photos.isNotEmpty) {
        setState(() {
          _existingPhoto = photos.first;
          _selectedImage = File(_existingPhoto!.imagePath);
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _quantityController.dispose();
    _phoneController.dispose();
    _materialCostController.dispose();
    _testsCountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _selectDate(
    BuildContext context,
    DateTime initialDate,
    ValueChanged<DateTime> onDateSelected,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != initialDate) {
      onDateSelected(picked);
    }
  }

  void _saveDevice() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;
    final schedulePolicy = const MaintenanceSchedulePolicy();
    if (!schedulePolicy.isInFuture(_nextMaintenanceDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى اختيار موعد صيانة مستقبلي عند الساعة 09:00 أو بعده.',
          ),
        ),
      );
      return;
    }
    setState(() => _isSaving = true);
    late final DeviceSaveResult saveResult;
    try {
      if (widget.device != null) {
        widget.device!.name = _nameController.text;
        widget.device!.type = _typeController.text;
        widget.device!.quantity = int.tryParse(_quantityController.text) ?? 1;
        widget.device!.phoneNumber = _phoneController.text;
        widget.device!.materialCost =
            double.tryParse(_materialCostController.text) ?? 0.0;
        widget.device!.testsCount =
            int.tryParse(_testsCountController.text) ?? 0;
        widget.device!.creationDate = _creationDate;
        widget.device!.nextMaintenanceDate = _nextMaintenanceDate;
        widget.device!.notes = _notesController.text.isEmpty
            ? null
            : _notesController.text;

        PhotoRecord? newPhoto;
        if (_selectedImage != null &&
            (_existingPhoto == null ||
                _selectedImage!.path != _existingPhoto!.imagePath)) {
          final directory = await getApplicationDocumentsDirectory();
          final imageId = const Uuid().v4();
          final String path = '${directory.path}/$imageId.jpg';
          final savedImage = await _selectedImage!.copy(path);
          newPhoto = PhotoRecord(
            imagePath: savedImage.path,
            note: 'صورة الجهاز: ${widget.device!.name}',
          );
        }
        saveResult = await ref
            .read(deviceRepositoryProvider)
            .updateDeviceWithPhoto(
              widget.device!,
              newPhoto,
              (_selectedImage != null &&
                      _selectedImage!.path != _existingPhoto?.imagePath)
                  ? _existingPhoto
                  : null,
            );
        _savedDeviceId = widget.device!.id;
      } else {
        final newDevice = Device(
          name: _nameController.text,
          type: _typeController.text,
          quantity: int.tryParse(_quantityController.text) ?? 1,
          phoneNumber: _phoneController.text,
          materialCost: double.tryParse(_materialCostController.text) ?? 0.0,
          testsCount: int.tryParse(_testsCountController.text) ?? 0,
          creationDate: _creationDate,
          nextMaintenanceDate: _nextMaintenanceDate,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
        );

        PhotoRecord? newPhoto;
        if (_selectedImage != null) {
          final directory = await getApplicationDocumentsDirectory();
          final imageId = const Uuid().v4();
          final String path = '${directory.path}/$imageId.jpg';
          final savedImage = await _selectedImage!.copy(path);
          newPhoto = PhotoRecord(
            imagePath: savedImage.path,
            note: 'صورة الجهاز: ${newDevice.name}',
          );
        }

        saveResult = await ref
            .read(deviceRepositoryProvider)
            .addDeviceWithPhoto(newDevice, widget.lab, newPhoto);
        _savedDeviceId = newDevice.id;
      }

      ref.invalidate(devicesByLabProvider(widget.lab.id));
      if (widget.device != null) {
        ref.invalidate(photosByDeviceProvider(widget.device!.id));
      }
      ref.invalidate(analyticsProvider);
      ref.invalidate(phoneRecordsProvider);

      if (!saveResult.notification.isSuccess) {
        if (mounted) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(saveResult.userMessage),
              action: SnackBarAction(
                label: 'إعادة المحاولة',
                onPressed: () => _retryNotification(_savedDeviceId ?? 0),
              ),
            ),
          );
        }
        return;
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(saveResult.userMessage)));
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
      }
    }
  }

  Future<void> _retryNotification(int deviceId) async {
    if (deviceId <= 0 || _isSaving) return;
    setState(() => _isSaving = true);
    final result = await ref
        .read(deviceRepositoryProvider)
        .retryNotificationSync(deviceId);
    ref.invalidate(notificationSyncByDeviceProvider(deviceId));
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.isSuccess ? 'تمت إعادة جدولة إشعار الصيانة.' : result.message,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة جهاز'), centerTitle: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.surface.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'اسم الجهاز',
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  validator: (value) => FormValidators.requiredText(
                    value,
                    fieldName: 'اسم الجهاز',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _typeController,
                  decoration: InputDecoration(
                    labelText: 'نوع الجهاز',
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  validator: (value) => FormValidators.requiredText(
                    value,
                    fieldName: 'نوع الجهاز',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _quantityController,
                  decoration: InputDecoration(
                    labelText: 'العدد',
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      FormValidators.positiveInteger(value, fieldName: 'العدد'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'رقم الهاتف',
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: FormValidators.optionalPhone,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _materialCostController,
                  decoration: InputDecoration(
                    labelText: 'سعر المواد',
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) => FormValidators.nonNegativeDecimal(
                    value,
                    fieldName: 'سعر المواد',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _testsCountController,
                  decoration: InputDecoration(
                    labelText: 'عدد الفحوصات',
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) => FormValidators.nonNegativeInteger(
                    value,
                    fieldName: 'عدد الفحوصات',
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  tileColor: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.1),
                  title: const Text('تاريخ الإنشاء'),
                  subtitle: Text(
                    _creationDate.toLocal().toString().split(' ')[0],
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectDate(
                    context,
                    _creationDate,
                    (date) => setState(() => _creationDate = date),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: 'الملاحظات',
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                ListTile(
                  tileColor: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.1),
                  title: const Text('موعد الصيانة الدورية'),
                  subtitle: Text(
                    _nextMaintenanceDate.toLocal().toString().split(' ')[0],
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectDate(
                    context,
                    _nextMaintenanceDate,
                    (date) => setState(
                      () => _nextMaintenanceDate =
                          const MaintenanceSchedulePolicy().atDefaultTime(date),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_selectedImage != null)
                  Image.file(
                    _selectedImage!,
                    cacheHeight: 450,
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image),
                  label: const Text('إرفاق صورة (اختياري)'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveDevice,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    _isSaving ? 'جارٍ الحفظ...' : 'حفظ الجهاز',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
