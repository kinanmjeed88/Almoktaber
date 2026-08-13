import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/lab.dart';
import '../../../core/theme/glassmorphism.dart';
import '../data/lab_repository.dart';
import 'lab_details_screen.dart';
import '../../../features/dashboard/analytics_screen.dart';
import '../../../features/phone_directory/data/phone_directory_repository.dart';
import '../../../core/widgets/global_footer.dart';

final labSearchQueryProvider = StateProvider<String>((ref) => '');

class LabsScreen extends ConsumerStatefulWidget {
  const LabsScreen({super.key});

  @override
  ConsumerState<LabsScreen> createState() => _LabsScreenState();
}

class _LabsScreenState extends ConsumerState<LabsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labsAsync = ref.watch(labsProvider);
    final searchQuery = ref.watch(labSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('المختبرات'), centerTitle: true),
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GlassMorphism(
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) =>
                      ref.read(labSearchQueryProvider.notifier).state = value,
                  decoration: InputDecoration(
                    hintText: 'البحث عن مختبر...',
                    prefixIcon: Icon(
                      Icons.search,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.red),
                            onPressed: () {
                              _searchController.clear();
                              ref.read(labSearchQueryProvider.notifier).state =
                                  '';
                            },
                            tooltip: 'مسح البحث',
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    hintStyle: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            Expanded(
              child: labsAsync.when(
                data: (labs) {
                  final filteredLabs = labs
                      .where(
                        (lab) => lab.name.toLowerCase().contains(
                          searchQuery.toLowerCase(),
                        ),
                      )
                      .toList();
                  if (filteredLabs.isEmpty) {
                    return const Center(
                      child: Text(
                        'لا توجد مختبرات مطابقة',
                        style: TextStyle(fontSize: 18),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredLabs.length,
                    itemBuilder: (context, index) {
                      final lab = filteredLabs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: GlassMorphism(
                          child: ListTile(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      LabDetailsScreen(lab: lab),
                                ),
                              );
                            },
                            title: Text(
                              lab.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              'الموقع: ${lab.location}',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.edit,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                  ),
                                  tooltip: 'تعديل المختبر',
                                  onPressed: () {
                                    _showAddLabDialog(context, ref, lab: lab);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  tooltip: 'حذف المختبر',
                                  onPressed: () =>
                                      _confirmDeleteLab(context, ref, lab),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(child: Text('خطأ: $e')),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const GlobalFooter(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddLabDialog(context, ref);
        },
        tooltip: 'إضافة مختبر جديد',
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _confirmDeleteLab(
    BuildContext context,
    WidgetRef ref,
    Lab lab,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
          'هل أنت متأكد من حذف المختبر "${lab.name}"؟ سيتم حذف جميع الأجهزة المرتبطة به أيضاً.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (result == true) {
      try {
        await ref.read(labRepositoryProvider).deleteLab(lab.id);
        ref.invalidate(labsProvider);
        ref.invalidate(analyticsProvider);
        ref.invalidate(phoneRecordsProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('تم حذف المختبر بنجاح')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحذف: $e')));
        }
      }
    }
  }

  void _showAddLabDialog(BuildContext context, WidgetRef ref, {Lab? lab}) {
    final nameController = TextEditingController(text: lab?.name ?? '');
    final locationController = TextEditingController(text: lab?.location ?? '');
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(lab == null ? 'إضافة مختبر جديد' : 'تعديل المختبر'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  autofocus: true,
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'اسم المختبر'),
                ),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(labelText: 'الموقع'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        if (nameController.text.isNotEmpty &&
                            locationController.text.isNotEmpty) {
                          setState(() => isSaving = true);
                          try {
                            final newLab = Lab(
                              name: nameController.text,
                              location: locationController.text,
                            );
                            if (lab != null) {
                              newLab.id = lab.id;
                              await ref
                                  .read(labRepositoryProvider)
                                  .updateLab(newLab);
                            } else {
                              await ref
                                  .read(labRepositoryProvider)
                                  .addLab(newLab);
                            }
                            ref.invalidate(labsProvider);
                            ref.invalidate(analyticsProvider);
                            ref.invalidate(phoneRecordsProvider);
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('تم حفظ المختبر بنجاح'),
                                ),
                              );
                            }
                          } catch (e) {
                            setState(() => isSaving = false);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('حدث خطأ: $e')),
                              );
                            }
                          }
                        }
                      },
                child: isSaving
                    ? const Text('جارٍ الحفظ...')
                    : const Text('حفظ'),
              ),
            ],
          );
        },
      ),
    );
  }
}
