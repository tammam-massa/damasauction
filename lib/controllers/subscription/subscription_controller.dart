import 'dart:convert';
import 'dart:io';
import 'package:damasauction/models/subscription/subscription_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

class SubscriptionController extends GetxController {
  final RxList<SubscriptionModel> subscriptions = <SubscriptionModel>[].obs;
  final RxBool isLoading = false.obs;
  final GetStorage _storage = GetStorage();
  static const String _storageKey = 'subscriptions';

  @override
  void onInit() {
    super.onInit();
    _loadSubscriptions();
    if (subscriptions.isEmpty) {
      _loadSampleData();
    }
  }

  void _loadSubscriptions() {
    final data = _storage.read<List<dynamic>>(_storageKey);
    if (data != null) {
      subscriptions.value = data
          .map((e) =>
              SubscriptionModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
  }

  void _saveSubscriptions() {
    _storage.write(
        _storageKey, subscriptions.map((e) => e.toJson()).toList());
  }

  void _loadSampleData() {
    final now = DateTime.now();
    final dateFormat = DateFormat('yyyy-MM-dd');
    subscriptions.value = [
      SubscriptionModel(
        id: '1',
        name: 'الباقة الأساسية',
        startDate: dateFormat.format(now.subtract(const Duration(days: 30))),
        endDate: dateFormat.format(now.add(const Duration(days: 335))),
        durationDays: 365,
        status: 'active',
        price: 99.99,
        description: 'اشتراك أساسي لمدة سنة',
      ),
      SubscriptionModel(
        id: '2',
        name: 'الباقة المميزة',
        startDate: dateFormat.format(now.subtract(const Duration(days: 60))),
        endDate: dateFormat.format(now.subtract(const Duration(days: 5))),
        durationDays: 30,
        status: 'expired',
        price: 49.99,
        description: 'اشتراك مميز شهري',
      ),
      SubscriptionModel(
        id: '3',
        name: 'باقة الإعلانات',
        startDate: dateFormat.format(now.subtract(const Duration(days: 10))),
        endDate: dateFormat.format(now.add(const Duration(days: 80))),
        durationDays: 90,
        status: 'active',
        price: 149.99,
        description: 'باقة إعلانات لمدة 3 أشهر',
      ),
    ];
    _saveSubscriptions();
  }

  void renewSubscription(String subscriptionId, int durationDays) {
    final index = subscriptions.indexWhere((s) => s.id == subscriptionId);
    if (index == -1) return;

    final now = DateTime.now();
    final dateFormat = DateFormat('yyyy-MM-dd');
    final newEndDate = now.add(Duration(days: durationDays));

    subscriptions[index] = subscriptions[index].copyWith(
      startDate: dateFormat.format(now),
      endDate: dateFormat.format(newEndDate),
      durationDays: durationDays,
      status: 'active',
    );
    _saveSubscriptions();
    subscriptions.refresh();
  }

  Future<String> exportSubscriptions() async {
    final jsonList = subscriptions.map((s) => s.toJson()).toList();
    final jsonString =
        const JsonEncoder.withIndent('  ').convert({'subscriptions': jsonList});

    final directory = Directory('/storage/emulated/0/Download');
    final downloadsDir =
        directory.existsSync() ? directory : await _getFallbackDir();
    final filePath = p.join(
        downloadsDir.path, 'subscriptions_${DateTime.now().millisecondsSinceEpoch}.json');
    final file = File(filePath);
    await file.writeAsString(jsonString);

    return filePath;
  }

  Future<Directory> _getFallbackDir() async {
    final dir = Directory('/tmp/damasauction_exports');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  Future<void> shareExportedFile() async {
    try {
      final filePath = await exportSubscriptions();
      await Share.shareXFiles([XFile(filePath)],
          text: 'subscriptions_export'.tr);
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'export_failed'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
    }
  }

  Future<void> importSubscriptions(String jsonString) async {
    try {
      final Map<String, dynamic> data = json.decode(jsonString);
      final List<dynamic> jsonList = data['subscriptions'] ?? [];
      final imported = jsonList
          .map((e) =>
              SubscriptionModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      if (imported.isEmpty) {
        Get.snackbar(
          'error'.tr,
          'no_subscriptions_found'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade100,
        );
        return;
      }

      final existingIds = subscriptions.map((s) => s.id).toSet();
      int addedCount = 0;
      int updatedCount = 0;

      for (final sub in imported) {
        if (existingIds.contains(sub.id)) {
          final idx = subscriptions.indexWhere((s) => s.id == sub.id);
          subscriptions[idx] = sub;
          updatedCount++;
        } else {
          subscriptions.add(sub);
          addedCount++;
        }
      }

      _saveSubscriptions();
      subscriptions.refresh();

      Get.snackbar(
        'success'.tr,
        '${'imported'.tr}: $addedCount ${'new'.tr}, $updatedCount ${'updated_items'.tr}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'import_failed'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
      );
    }
  }

  String getRemainingDays(SubscriptionModel sub) {
    final end = DateTime.tryParse(sub.endDate);
    if (end == null) return '0';
    final remaining = end.difference(DateTime.now()).inDays;
    return remaining > 0 ? remaining.toString() : '0';
  }

  Color getStatusColor(SubscriptionModel sub) {
    if (sub.isExpired || sub.status == 'expired') return Colors.red;
    if (sub.status == 'active') return const Color(0xff4ED56D);
    return Colors.orange;
  }

  String getStatusText(SubscriptionModel sub) {
    if (sub.isExpired || sub.status == 'expired') return 'expired'.tr;
    if (sub.status == 'active') return 'active'.tr;
    return 'inactive'.tr;
  }

  IconData getStatusIcon(SubscriptionModel sub) {
    if (sub.isExpired || sub.status == 'expired') return Icons.cancel;
    if (sub.status == 'active') return Icons.check_circle;
    return Icons.pause_circle;
  }
}
