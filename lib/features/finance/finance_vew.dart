import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';

// ==================== MODELS ====================

enum BudgetType { yearly, custom }

class BudgetItem {
  String id;
  String name;
  double amount;
  String notes;
  bool isPurchased;
  DateTime? purchaseDate;
  String currency;

  BudgetItem({
    required this.id,
    required this.name,
    required this.amount,
    this.notes = '',
    this.isPurchased = false,
    this.purchaseDate,
    this.currency = '₦',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'notes': notes,
        'isPurchased': isPurchased,
        'purchaseDate': purchaseDate?.toIso8601String(),
        'currency': currency,
      };

  factory BudgetItem.fromJson(Map<String, dynamic> json) => BudgetItem(
        id: json['id'],
        name: json['name'],
        amount: (json['amount'] as num).toDouble(),
        notes: json['notes'] ?? '',
        isPurchased: json['isPurchased'] ?? false,
        purchaseDate: json['purchaseDate'] != null
            ? DateTime.parse(json['purchaseDate'])
            : null,
        currency: json['currency'] ?? '₦',
      );

  BudgetItem copyWith({
    String? id,
    String? name,
    double? amount,
    String? notes,
    bool? isPurchased,
    DateTime? purchaseDate,
    String? currency,
  }) {
    return BudgetItem(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      notes: notes ?? this.notes,
      isPurchased: isPurchased ?? this.isPurchased,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      currency: currency ?? this.currency,
    );
  }
}

class BudgetCategory {
  String id;
  String name;
  List<BudgetItem> items;
  String? description;

  BudgetCategory({
    required this.id,
    required this.name,
    this.items = const [],
    this.description,
  });

  double get totalPlanned =>
      items.fold(0, (sum, item) => sum + item.amount);
  
  double get totalSpent =>
      items.where((i) => i.isPurchased).fold(0, (sum, item) => sum + item.amount);
  
  int get completedItems =>
      items.where((i) => i.isPurchased).length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'items': items.map((i) => i.toJson()).toList(),
        'description': description,
      };

  factory BudgetCategory.fromJson(Map<String, dynamic> json) =>
      BudgetCategory(
        id: json['id'],
        name: json['name'],
        items: (json['items'] as List)
            .map((i) => BudgetItem.fromJson(i))
            .toList(),
        description: json['description'],
      );
}

class Budget {
  String id;
  String name;
  BudgetType type;
  int? year;
  List<BudgetCategory> categories;
  String? folderId;
  DateTime createdAt;
  DateTime? lastModified;
  bool isArchived;

  Budget({
    required this.id,
    required this.name,
    required this.type,
    this.year,
    this.categories = const [],
    this.folderId,
    required this.createdAt,
    this.lastModified,
    this.isArchived = false,
  });

  double get grandTotal =>
      categories.fold(0, (sum, cat) => sum + cat.totalPlanned);
  
  double get totalSpent =>
      categories.fold(0, (sum, cat) => sum + cat.totalSpent);
  
  double get remaining => grandTotal - totalSpent;
  
  int get totalItems =>
      categories.fold(0, (sum, cat) => sum + cat.items.length);
  
  double get completionRate {
    if (totalItems == 0) return 0;
    int completed = categories.fold(
      0,
      (sum, cat) => sum + cat.completedItems,
    );
    return completed / totalItems;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.toString(),
        'year': year,
        'categories': categories.map((c) => c.toJson()).toList(),
        'folderId': folderId,
        'createdAt': createdAt.toIso8601String(),
        'lastModified': lastModified?.toIso8601String(),
        'isArchived': isArchived,
      };

  factory Budget.fromJson(Map<String, dynamic> json) => Budget(
        id: json['id'],
        name: json['name'],
        type: json['type'].toString().contains('yearly')
            ? BudgetType.yearly
            : BudgetType.custom,
        year: json['year'],
        categories: (json['categories'] as List)
            .map((c) => BudgetCategory.fromJson(c))
            .toList(),
        folderId: json['folderId'],
        createdAt: DateTime.parse(json['createdAt']),
        lastModified: json['lastModified'] != null
            ? DateTime.parse(json['lastModified'])
            : null,
        isArchived: json['isArchived'] ?? false,
      );
}

class Folder {
  String id;
  String name;
  String? description;
  Color color;
  int iconCodePoint;

  Folder({
    required this.id,
    required this.name,
    this.description,
    required this.color,
    required this.iconCodePoint,
  });

  IconData get icon => IconData(iconCodePoint, fontFamily: 'CupertinoIcons', fontPackage: 'cupertino_icons');

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'color': color.value,
        'iconCodePoint': iconCodePoint,
      };

  factory Folder.fromJson(Map<String, dynamic> json) => Folder(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        color: Color(json['color']),
        iconCodePoint: json['iconCodePoint'],
      );
}

// ==================== FINANCE CONTROLLER ====================

class FinanceController extends GetxController {
  final box = GetStorage();

  var budgets = <Budget>[].obs;
  var folders = <Folder>[].obs;
  var selectedTab = 0.obs;
  var showArchived = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  void loadData() {
    loadBudgets();
    loadFolders();
  }

  void loadBudgets() {
    try {
      final saved = box.read('finance_budgets');
      if (saved != null) {
        final List decoded = jsonDecode(saved);
        budgets.value = decoded.map((b) => Budget.fromJson(b)).toList();
      } else {
        // Load default 2026 budget
        _loadDefault2026Budget();
      }
    } catch (e) {
      print('Error loading budgets: $e');
      budgets.value = [];
    }
  }

  void _loadDefault2026Budget() {
    final budget2026 = Budget(
      id: 'budget_2026_default',
      name: '2026 Budget & Wishlist',
      type: BudgetType.yearly,
      year: 2026,
      createdAt: DateTime.now(),
      categories: [
        BudgetCategory(
          id: 'cat_essentials',
          name: 'Essentials & Basics',
          items: [
            BudgetItem(id: 'item_1', name: 'Bible (NIV)', amount: 8000, notes: 'Spiritual non-negotiable'),
            BudgetItem(id: 'item_2', name: 'Black & Blue Hoodie', amount: 12500, notes: 'Fellowship + daily wear'),
            BudgetItem(id: 'item_3', name: 'Blue Jean', amount: 10000, notes: 'Go-with-anything'),
            BudgetItem(id: 'item_4', name: 'Black Jean', amount: 10000, notes: 'Church + formal casual'),
            BudgetItem(id: 'item_5', name: 'Fix Fingerprint', amount: 15000, notes: 'Productivity + security'),
            BudgetItem(id: 'item_6', name: 'Roll-on + Toiletries', amount: 5000, notes: 'Confidence upgrade'),
            BudgetItem(id: 'item_7', name: 'Simple Shirt (2 pieces)', amount: 12000, notes: 'Attend life without shame'),
          ],
        ),
        BudgetCategory(
          id: 'cat_productivity',
          name: 'Productivity Tools',
          items: [
            BudgetItem(id: 'item_8', name: 'External SSD (500GB)', amount: 40000, notes: 'Projects, backups'),
            BudgetItem(id: 'item_9', name: 'Wireless Mouse', amount: 6500, notes: 'Wrist peace'),
            BudgetItem(id: 'item_10', name: 'Power Bank (20k mAh)', amount: 17500, notes: 'Light no dey stable'),
          ],
        ),
        BudgetCategory(
          id: 'cat_highvalue',
          name: 'High-Value Tech',
          items: [
            BudgetItem(id: 'item_11', name: 'MacBook M1', amount: 700000, notes: 'Career asset'),
            BudgetItem(id: 'item_12', name: 'iPhone 14', amount: 600000, notes: 'Not urgent'),
            BudgetItem(id: 'item_13', name: 'Wide Monitor (24-27")', amount: 215000, notes: 'Desk setup'),
            BudgetItem(id: 'item_14', name: 'Samsung Tablet A9 Plus', amount: 205000, notes: 'Medium priority'),
            BudgetItem(id: 'item_15', name: 'HP Budget Laptop', amount: 250000, notes: 'Service + kindness'),
          ],
        ),
      ],
    );
    budgets.add(budget2026);
    saveBudgets();
  }

  void saveBudgets() {
    try {
      final json = budgets.map((b) => b.toJson()).toList();
      box.write('finance_budgets', jsonEncode(json));
    } catch (e) {
      print('Error saving budgets: $e');
    }
  }

  void loadFolders() {
    try {
      final saved = box.read('finance_folders');
      if (saved != null) {
        final List decoded = jsonDecode(saved);
        folders.value = decoded.map((f) => Folder.fromJson(f)).toList();
      }
    } catch (e) {
      print('Error loading folders: $e');
      folders.value = [];
    }
  }

  void saveFolders() {
    try {
      final json = folders.map((f) => f.toJson()).toList();
      box.write('finance_folders', jsonEncode(json));
    } catch (e) {
      print('Error saving folders: $e');
    }
  }

  void createBudget(Budget budget) {
    budgets.insert(0, budget);
    saveBudgets();
    HapticFeedback.mediumImpact();
  }

  void updateBudget(Budget budget) {
    final index = budgets.indexWhere((b) => b.id == budget.id);
    if (index != -1) {
      budget.lastModified = DateTime.now();
      budgets[index] = budget;
      saveBudgets();
      HapticFeedback.lightImpact();
    }
  }

  void deleteBudget(String id) {
    budgets.removeWhere((b) => b.id == id);
    saveBudgets();
    HapticFeedback.heavyImpact();
  }

  void archiveBudget(String id) {
    final index = budgets.indexWhere((b) => b.id == id);
    if (index != -1) {
      budgets[index].isArchived = !budgets[index].isArchived;
      saveBudgets();
      HapticFeedback.mediumImpact();
    }
  }

  void createFolder(Folder folder) {
    folders.add(folder);
    saveFolders();
    HapticFeedback.mediumImpact();
  }

  void updateFolder(Folder folder) {
    final index = folders.indexWhere((f) => f.id == folder.id);
    if (index != -1) {
      folders[index] = folder;
      saveFolders();
      HapticFeedback.lightImpact();
    }
  }

  void deleteFolder(String id) {
    // Unassign budgets from this folder
    for (var budget in budgets) {
      if (budget.folderId == id) {
        budget.folderId = null;
      }
    }
    folders.removeWhere((f) => f.id == id);
    saveFolders();
    saveBudgets();
    HapticFeedback.heavyImpact();
  }

  List<Budget> get yearlyBudgets =>
      budgets.where((b) => b.type == BudgetType.yearly && (!b.isArchived || showArchived.value)).toList()
        ..sort((a, b) => (b.year ?? 0).compareTo(a.year ?? 0));

  List<Budget> get customBudgets =>
      budgets.where((b) => b.type == BudgetType.custom && (!b.isArchived || showArchived.value)).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<Budget> getBudgetsByFolder(String folderId) =>
      budgets.where((b) => b.folderId == folderId && !b.isArchived).toList();

  int getFolderBudgetCount(String folderId) =>
      budgets.where((b) => b.folderId == folderId && !b.isArchived).length;
}

// ==================== FINANCE VIEW ====================

class FinanceView extends StatelessWidget {
  const FinanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FinanceController());

    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.calendar),
            label: 'Yearly',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.doc_text),
            label: 'Custom',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.folder),
            label: 'Folders',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        controller.selectedTab.value = index;
        if (index == 0) return const YearlyBudgetsTab();
        if (index == 1) return const CustomBudgetsTab();
        return const FoldersTab();
      },
    );
  }
}

// ==================== YEARLY BUDGETS TAB ====================

class YearlyBudgetsTab extends StatelessWidget {
  const YearlyBudgetsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FinanceController>();

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Yearly Budgets'),
      ),
      child: SafeArea(
        child: Obx(() {
          final budgets = controller.yearlyBudgets;

          if (budgets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    CupertinoIcons.calendar_badge_plus,
                    size: 64,
                    color: CupertinoColors.systemGrey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No yearly budgets yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create your first budget to start tracking',
                    style: TextStyle(
                      fontSize: 14,
                      color: CupertinoColors.systemGrey2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  CupertinoButton.filled(
                    child: const Text('Create Yearly Budget'),
                    onPressed: () => _showCreateBudgetSheet(context, true),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: budgets.length,
            itemBuilder: (context, index) {
              final budget = budgets[index];
              return YearlyBudgetCard(budget: budget);
            },
          );
        }),
      ),
    );
  }

  void _showCreateBudgetSheet(BuildContext context, bool isYearly) {
    Get.bottomSheet(
      CreateBudgetSheet(isYearly: isYearly),
      isScrollControlled: true,
      isDismissible: true,
    );
  }
}

class YearlyBudgetCard extends StatelessWidget {
  final Budget budget;

  const YearlyBudgetCard({super.key, required this.budget});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          Get.to(() => BudgetDetailView(budget: budget));
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: CupertinoDynamicColor.resolve(
              CupertinoColors.secondarySystemBackground,
              context,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      budget.year.toString(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: CupertinoColors.systemBlue,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(budget.completionRate * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: budget.completionRate > 0.7
                          ? CupertinoColors.systemGreen
                          : CupertinoColors.systemOrange,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: folders.length,
            itemBuilder: (context, index) {
              final folder = folders[index];
              final budgetCount = controller.getFolderBudgetCount(folder.id);
              return FolderCard(folder: folder, budgetCount: budgetCount);
            },
          );
        }),
      ),
    );
  }

  void _showCreateFolderSheet(BuildContext context) {
    Get.bottomSheet(
      const CreateFolderSheet(),
      isScrollControlled: true,
      isDismissible: true,
    );
  }
}

class FolderCard extends StatelessWidget {
  final Folder folder;
  final int budgetCount;

  const FolderCard({super.key, required this.folder, required this.budgetCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          Get.to(() => FolderBudgetsView(folder: folder));
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CupertinoDynamicColor.resolve(
              CupertinoColors.secondarySystemBackground,
              context,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: folder.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  folder.icon,
                  color: folder.color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      folder.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (folder.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        folder.description!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: CupertinoColors.systemGrey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$budgetCount',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    'budgets',
                    style: TextStyle(
                      fontSize: 12,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== BUDGET DETAIL VIEW ====================

class BudgetDetailView extends StatefulWidget {
  final Budget budget;

  const BudgetDetailView({super.key, required this.budget});

  @override
  State<BudgetDetailView> createState() => _BudgetDetailViewState();
}

class _BudgetDetailViewState extends State<BudgetDetailView> {
  final Map<String, bool> _expandedCategories = {};
  bool _showChart = false;

  @override
  void initState() {
    super.initState();
    for (var category in widget.budget.categories) {
      _expandedCategories[category.id] = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(widget.budget.name),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              child: Icon(_showChart ? CupertinoIcons.list_bullet : CupertinoIcons.chart_bar),
              onPressed: () {
                setState(() => _showChart = !_showChart);
                HapticFeedback.selectionClick();
              },
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              child: const Icon(CupertinoIcons.ellipsis_circle),
              onPressed: () => _showOptionsMenu(context),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Budget Summary Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    CupertinoColors.systemBlue.withOpacity(0.1),
                    CupertinoColors.systemIndigo.withOpacity(0.1),
                  ],
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSummaryItem('Total', _formatAmount(widget.budget.grandTotal), CupertinoColors.systemBlue),
                      _buildSummaryItem('Spent', _formatAmount(widget.budget.totalSpent), CupertinoColors.systemGreen),
                      _buildSummaryItem('Remaining', _formatAmount(widget.budget.remaining), CupertinoColors.systemOrange),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: widget.budget.completionRate,
                      backgroundColor: CupertinoColors.systemGrey5,
                      valueColor: AlwaysStoppedAnimation(
                        widget.budget.completionRate > 0.7
                            ? CupertinoColors.systemGreen
                            : CupertinoColors.systemOrange,
                      ),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.budget.completionRate > 0 ? (widget.budget.completionRate * 100).toStringAsFixed(1) : '0'}% Complete • ${widget.budget.totalItems} Items',
                    style: const TextStyle(
                      fontSize: 13,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ],
              ),
            ),
            // Chart or Category List
            Expanded(
              child: _showChart
                  ? BudgetChartView(budget: widget.budget)
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: widget.budget.categories.length,
                      itemBuilder: (context, index) {
                        final category = widget.budget.categories[index];
                        return CategorySection(
                          category: category,
                          budget: widget.budget,
                          isExpanded: _expandedCategories[category.id] ?? true,
                          onToggle: () {
                            setState(() {
                              _expandedCategories[category.id] = !(_expandedCategories[category.id] ?? true);
                            });
                            HapticFeedback.selectionClick();
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: CupertinoColors.systemGrey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  void _showOptionsMenu(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Budget Options'),
        actions: [
          CupertinoActionSheetAction(
            child: const Text('Edit Budget'),
            onPressed: () {
              Get.back();
              // TODO: Navigate to edit screen
            },
          ),
          CupertinoActionSheetAction(
            child: Text(widget.budget.isArchived ? 'Unarchive' : 'Archive'),
            onPressed: () {
              Get.back();
              _archiveBudget();
            },
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            child: const Text('Delete Budget'),
            onPressed: () {
              Get.back();
              _showDeleteDialog(context);
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel'),
          onPressed: () => Get.back(),
        ),
      ),
    );
  }

  void _archiveBudget() {
    final controller = Get.find<FinanceController>();
    controller.archiveBudget(widget.budget.id);
    Get.back();
  }

  void _showDeleteDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Budget'),
        content: const Text('Are you sure? This action cannot be undone.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Get.back(),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              final controller = Get.find<FinanceController>();
              controller.deleteBudget(widget.budget.id);
              Get.back(); // Close dialog
              Get.back(); // Close detail view
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    final formatter = NumberFormat.currency(symbol: '₦', decimalDigits: 0);
    return formatter.format(amount);
  }
}

// ==================== BUDGET CHART VIEW ====================

class BudgetChartView extends StatelessWidget {
  final Budget budget;

  const BudgetChartView({super.key, required this.budget});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Category Breakdown',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: PieChart(
              PieChartData(
                sections: _buildPieSections(),
                sectionsSpace: 2,
                centerSpaceRadius: 60,
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 32),
          ..._buildLegend(),
          const SizedBox(height: 32),
          const Text(
            'Spending Progress',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ..._buildProgressBars(),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections() {
    final colors = [
      CupertinoColors.systemBlue,
      CupertinoColors.systemGreen,
      CupertinoColors.systemOrange,
      CupertinoColors.systemPurple,
      CupertinoColors.systemPink,
      CupertinoColors.systemTeal,
    ];

    return budget.categories.asMap().entries.map((entry) {
      final index = entry.key;
      final category = entry.value;
      final percentage = (category.totalPlanned / budget.grandTotal) * 100;

      return PieChartSectionData(
        color: colors[index % colors.length],
        value: category.totalPlanned,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: CupertinoColors.white,
        ),
      );
    }).toList();
  }

  List<Widget> _buildLegend() {
    final colors = [
      CupertinoColors.systemBlue,
      CupertinoColors.systemGreen,
      CupertinoColors.systemOrange,
      CupertinoColors.systemPurple,
      CupertinoColors.systemPink,
      CupertinoColors.systemTeal,
    ];

    return budget.categories.asMap().entries.map((entry) {
      final index = entry.key;
      final category = entry.value;

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: colors[index % colors.length],
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                category.name,
                style: const TextStyle(fontSize: 15),
              ),
            ),
            Text(
              _formatAmount(category.totalPlanned),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildProgressBars() {
    return budget.categories.map((category) {
      final progress = category.totalPlanned > 0 
          ? category.totalSpent / category.totalPlanned 
          : 0.0;

      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  category.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${_formatAmount(category.totalSpent)} / ${_formatAmount(category.totalPlanned)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: CupertinoColors.systemGrey5,
                valueColor: AlwaysStoppedAnimation(
                  progress > 0.9
                      ? CupertinoColors.systemRed
                      : progress > 0.7
                          ? CupertinoColors.systemOrange
                          : CupertinoColors.systemGreen,
                ),
                minHeight: 8,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  String _formatAmount(double amount) {
    final formatter = NumberFormat.currency(symbol: '₦', decimalDigits: 0);
    return formatter.format(amount);
  }
}

// ==================== CATEGORY SECTION ====================

class CategorySection extends StatelessWidget {
  final BudgetCategory category;
  final Budget budget;
  final bool isExpanded;
  final VoidCallback onToggle;

  const CategorySection({
    super.key,
    required this.category,
    required this.budget,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          color: CupertinoDynamicColor.resolve(
            CupertinoColors.secondarySystemBackground,
            context,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            GestureDetector(
              onTap: onToggle,
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${category.completedItems}/${category.items.length} items • ${_formatAmount(category.totalPlanned)}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: CupertinoColors.systemGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isExpanded
                          ? CupertinoIcons.chevron_up
                          : CupertinoIcons.chevron_down,
                      size: 20,
                      color: CupertinoColors.systemGrey,
                    ),
                  ],
                ),
              ),
            ),
            if (isExpanded)
              ...category.items.map((item) => BudgetItemRow(
                    item: item,
                    budget: budget,
                  )),
          ],
        ),
      ),
    );
  }

  String _formatAmount(double amount) {
    final formatter = NumberFormat.currency(symbol: '₦', decimalDigits: 0);
    return formatter.format(amount);
  }
}

// ==================== BUDGET ITEM ROW ====================

class BudgetItemRow extends StatelessWidget {
  final BudgetItem item;
  final Budget budget;

  const BudgetItemRow({super.key, required this.item, required this.budget});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FinanceController>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: CupertinoDynamicColor.resolve(
              CupertinoColors.separator,
              context,
            ).withOpacity(0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              item.isPurchased = !item.isPurchased;
              if (item.isPurchased) {
                item.purchaseDate = DateTime.now();
              } else {
                item.purchaseDate = null;
              }
              controller.updateBudget(budget);
            },
            child: Icon(
              item.isPurchased
                  ? CupertinoIcons.check_mark_circled_solid
                  : CupertinoIcons.circle,
              size: 24,
              color: item.isPurchased
                  ? CupertinoColors.systemGreen
                  : CupertinoColors.systemGrey,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    decoration: item.isPurchased ? TextDecoration.lineThrough : null,
                    color: item.isPurchased ? CupertinoColors.systemGrey : null,
                  ),
                ),
                if (item.notes.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.notes,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatAmount(item.amount),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: item.isPurchased
                  ? CupertinoColors.systemGreen
                  : CupertinoColors.systemBlue,
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    final formatter = NumberFormat.currency(symbol: '₦', decimalDigits: 0);
    return formatter.format(amount);
  }
}

// ==================== CREATE BUDGET SHEET ====================

class CreateBudgetSheet extends StatefulWidget {
  final bool isYearly;

  const CreateBudgetSheet({super.key, required this.isYearly});

  @override
  State<CreateBudgetSheet> createState() => _CreateBudgetSheetState();
}

class _CreateBudgetSheetState extends State<CreateBudgetSheet> {
  final nameController = TextEditingController();
  int selectedYear = DateTime.now().year;

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: CupertinoDynamicColor.resolve(
          CupertinoColors.systemBackground,
          context,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8, bottom: 8),
              width: 36,
              height: 5,
              decoration: BoxDecoration(
                color: CupertinoColors.systemGrey4,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: CupertinoDynamicColor.resolve(
                      CupertinoColors.separator,
                      context,
                    ),
                  ),
                ),
              ),
              child: Row(
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Cancel'),
                    onPressed: () => Get.back(),
                  ),
                  const Spacer(),
                  Text(
                    widget.isYearly ? 'New Yearly Budget' : 'New Custom Budget',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Create'),
                    onPressed: _createBudget,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Budget Name',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CupertinoTextField(
                    controller: nameController,
                    placeholder: widget.isYearly
                        ? '2027 Budget & Wishlist'
                        : 'Q1 Gadgets',
                    style: const TextStyle(fontSize: 16),
                  ),
                  if (widget.isYearly) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'Year',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 150,
                      child: CupertinoPicker(
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          setState(() {
                            selectedYear = DateTime.now().year + index - 2;
                          });
                        },
                        children: List.generate(10, (index) {
                          final year = DateTime.now().year + index - 2;
                          return Center(
                            child: Text(
                              year.toString(),
                              style: const TextStyle(fontSize: 20),
                            ),
                          );
                        }),
                        scrollController: FixedExtentScrollController(initialItem: 2),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _createBudget() {
    if (nameController.text.trim().isEmpty) return;

    final controller = Get.find<FinanceController>();
    final budget = Budget(
      id: 'budget_${DateTime.now().millisecondsSinceEpoch}',
      name: nameController.text.trim(),
      type: widget.isYearly ? BudgetType.yearly : BudgetType.custom,
      year: widget.isYearly ? selectedYear : null,
      createdAt: DateTime.now(),
      categories: [],
    );

    controller.createBudget(budget);
    Get.back();
    Get.to(() => BudgetDetailView(budget: budget));
  }
}

// ==================== CREATE FOLDER SHEET ====================

class CreateFolderSheet extends StatefulWidget {
  const CreateFolderSheet({super.key});

  @override
  State<CreateFolderSheet> createState() => _CreateFolderSheetState();
}

class _CreateFolderSheetState extends State<CreateFolderSheet> {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  Color selectedColor = CupertinoColors.systemBlue;
  int selectedIconCodePoint = 0xF44D; // folder icon

  final colors = [
    CupertinoColors.systemBlue,
    CupertinoColors.systemGreen,
    CupertinoColors.systemOrange,
    CupertinoColors.systemPurple,
    CupertinoColors.systemPink,
    CupertinoColors.systemTeal,
  ];

  final icons = [
    0xF44D, // folder
    0xF3FB, // briefcase
    0xF446, // heart
    0xF42F, // person
    0xF35E, // house
    0xF2DD, // star
  ];

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: CupertinoDynamicColor.resolve(
          CupertinoColors.systemBackground,
          context,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8, bottom: 8),
              width: 36,
              height: 5,
              decoration: BoxDecoration(
                color: CupertinoColors.systemGrey4,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: CupertinoDynamicColor.resolve(
                      CupertinoColors.separator,
                      context,
                    ),
                  ),
                ),
              ),
              child: Row(
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Cancel'),
                    onPressed: () => Get.back(),
                  ),
                  const Spacer(),
                  const Text(
                    'New Folder',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Create'),
                    onPressed: _createFolder,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Folder Name',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  CupertinoTextField(
                    controller: nameController,
                    placeholder: 'Personal, Tech, etc.',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Description (Optional)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  CupertinoTextField(
                    controller: descriptionController,
                    placeholder: 'Brief description',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Color',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    children: colors.map((color) {
                      final isSelected = selectedColor == color;
                      return GestureDetector(
                        onTap: () {
                          setState(() => selectedColor = color);
                          HapticFeedback.selectionClick();
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: CupertinoColors.white,  const SizedBox(height: 12),
              Text(
                budget.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Budget',
                          style: TextStyle(
                            fontSize: 12,
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatAmount(budget.grandTotal),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Spent',
                          style: TextStyle(
                            fontSize: 12,
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatAmount(budget.totalSpent),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: CupertinoColors.systemGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: budget.completionRate,
                  backgroundColor: CupertinoColors.systemGrey5,
                  valueColor: AlwaysStoppedAnimation(
                    budget.completionRate > 0.7
                        ? CupertinoColors.systemGreen
                        : CupertinoColors.systemOrange,
                  ),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatAmount(double amount) {
    final formatter = NumberFormat.currency(
      symbol: '₦',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }
}

// ==================== CUSTOM BUDGETS TAB ====================

class CustomBudgetsTab extends StatelessWidget {
  const CustomBudgetsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FinanceController>();

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Custom Budgets'),
      ),
      child: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Obx(() {
              final budgets = controller.customBudgets;

              if (budgets.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        CupertinoIcons.doc_text,
                        size: 64,
                        color: CupertinoColors.systemGrey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No custom budgets yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: CupertinoColors.systemGrey,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tap + to create one',
                        style: TextStyle(
                          fontSize: 14,
                          color: CupertinoColors.systemGrey2,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: budgets.length,
                itemBuilder: (context, index) {
                  final budget = budgets[index];
                  return CustomBudgetCard(budget: budget);
                },
              );
            }),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  _showCreateBudgetSheet(context, false);
                },
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        CupertinoColors.activeBlue,
                        CupertinoColors.systemIndigo,
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: CupertinoColors.activeBlue.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    CupertinoIcons.add,
                    color: CupertinoColors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateBudgetSheet(BuildContext context, bool isYearly) {
    Get.bottomSheet(
      CreateBudgetSheet(isYearly: isYearly),
      isScrollControlled: true,
      isDismissible: true,
    );
  }
}

class CustomBudgetCard extends StatelessWidget {
  final Budget budget;

  const CustomBudgetCard({super.key, required this.budget});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FinanceController>();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          Get.to(() => BudgetDetailView(budget: budget));
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CupertinoDynamicColor.resolve(
              CupertinoColors.secondarySystemBackground,
              context,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      budget.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (budget.folderId != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getFolderColor(budget.folderId!).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _getFolderName(budget.folderId!),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _getFolderColor(budget.folderId!),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    _formatAmount(budget.grandTotal),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${budget.totalItems} items',
                    style: const TextStyle(
                      fontSize: 13,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getFolderName(String folderId) {
    final controller = Get.find<FinanceController>();
    final folder = controller.folders.firstWhereOrNull((f) => f.id == folderId);
    return folder?.name ?? 'Unknown';
  }

  Color _getFolderColor(String folderId) {
    final controller = Get.find<FinanceController>();
    final folder = controller.folders.firstWhereOrNull((f) => f.id == folderId);
    return folder?.color ?? CupertinoColors.systemGrey;
  }

  String _formatAmount(double amount) {
    final formatter = NumberFormat.currency(symbol: '₦', decimalDigits: 0);
    return formatter.format(amount);
  }
}

// ==================== FOLDERS TAB ====================

class FoldersTab extends StatelessWidget {
  const FoldersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FinanceController>();

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Folders'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.add_circled),
          onPressed: () => _showCreateFolderSheet(context),
        ),
      ),
      child: SafeArea(
        child: Obx(() {
          final folders = controller.folders;

          if (folders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    CupertinoIcons.folder,
                    size: 64,
                    color: CupertinoColors.systemGrey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No folders yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Create folders to organize budgets',
                    style: TextStyle(
                      fontSize: 14,
                      color: CupertinoColors.systemGrey2,
                    ),
                  ),
                ],
            // ==================== FINAL COMPONENTS ====================

// Color Picker for Create Folder (continuation)
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      CupertinoColors.systemBlue,
                      CupertinoColors.systemGreen,
                      CupertinoColors.systemOrange,
                      CupertinoColors.systemRed,
                      CupertinoColors.systemPurple,
                      CupertinoColors.systemPink,
                      CupertinoColors.systemIndigo,
                      CupertinoColors.systemTeal,
                    ].map((color) {
                      final isSelected = color == _selectedColor;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedColor = color);
                          HapticFeedback.selectionClick();
                        },
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: CupertinoColors.white, width: 3)
                                : null,
                          ),
                          child: isSelected
                              ? const Icon(
                                  CupertinoIcons.check_mark,
                                  color: CupertinoColors.white,
                                  size: 20,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _createFolder() {
    if (_nameController.text.isEmpty) {
      return;
    }

    final controller = Get.find<FinanceController>();
    final folder = Folder(
      id: 'folder_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text,
      description: _descController.text.isEmpty ? null : _descController.text,
      color: _selectedColor,
      iconCodePoint: _selectedIconCodePoint,
    );

    controller.createFolder(folder);
    Get.back();
  }
}

// ==================== BUDGET ITEM DETAIL SHEET ====================

class BudgetItemDetailSheet extends StatelessWidget {
  final BudgetItem item;
  final Budget budget;
  final BudgetCategory category;

  const BudgetItemDetailSheet({
    super.key,
    required this.item,
    required this.budget,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
      decoration: const BoxDecoration(
        color: CupertinoColors.systemBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Close'),
                    onPressed: () => Get.back(),
                  ),
                  const Text(
                    'Item Details',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Icon(CupertinoIcons.ellipsis),
                    onPressed: () => _showItemOptions(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: item.isPurchased
                              ? CupertinoColors.systemGreen.withOpacity(0.2)
                              : CupertinoColors.systemBlue.withOpacity(0.2),
                        ),
                        child: Icon(
                          item.isPurchased
                              ? CupertinoIcons.check_mark_circled_solid
                              : CupertinoIcons.circle,
                          color: item.isPurchased
                              ? CupertinoColors.systemGreen
                              : CupertinoColors.systemBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              item.isPurchased ? 'Purchased' : 'Planned',
                              style: TextStyle(
                                fontSize: 14,
                                color: item.isPurchased
                                    ? CupertinoColors.systemGreen
                                    : CupertinoColors.systemOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildDetailRow(
                    'Amount',
                    _formatAmount(item.amount),
                    CupertinoIcons.money_dollar,
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                    'Category',
                    category.name,
                    CupertinoIcons.tag,
                  ),
                  if (item.notes.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildDetailRow(
                      'Notes',
                      item.notes,
                      CupertinoIcons.doc_text,
                    ),
                  ],
                  if (item.purchaseDate != null) ...[
                    const SizedBox(height: 16),
                    _buildDetailRow(
                      'Purchase Date',
                      DateFormat('MMM dd, yyyy').format(item.purchaseDate!),
                      CupertinoIcons.calendar,
                    ),
                  ],
                  const SizedBox(height: 32),
                  CupertinoButton.filled(
                    child: Text(item.isPurchased ? 'Mark as Planned' : 'Mark as Purchased'),
                    onPressed: () {
                      _togglePurchased();
                      Get.back();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: CupertinoColors.systemGrey,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: CupertinoColors.systemGrey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _togglePurchased() {
    final controller = Get.find<FinanceController>();
    final updatedItem = item.copyWith(
      isPurchased: !item.isPurchased,
      purchaseDate: !item.isPurchased ? DateTime.now() : null,
    );

    final categoryIndex = budget.categories.indexWhere((c) => c.id == category.id);
    final itemIndex = budget.categories[categoryIndex].items.indexWhere((i) => i.id == item.id);

    budget.categories[categoryIndex].items[itemIndex] = updatedItem;
    controller.updateBudget(budget);
  }

  void _showItemOptions(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Item Options'),
        actions: [
          CupertinoActionSheetAction(
            child: const Text('Edit Item'),
            onPressed: () {
              Get.back();
              // TODO: Implement edit functionality
            },
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            child: const Text('Delete Item'),
            onPressed: () {
              Get.back();
              _deleteItem();
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel'),
          onPressed: () => Get.back(),
        ),
      ),
    );
  }

  void _deleteItem() {
    final controller = Get.find<FinanceController>();
    final categoryIndex = budget.categories.indexWhere((c) => c.id == category.id);
    budget.categories[categoryIndex].items.removeWhere((i) => i.id == item.id);
    controller.updateBudget(budget);
    Get.back();
  }

  String _formatAmount(double amount) {
    final formatter = NumberFormat.currency(symbol: '₦', decimalDigits: 0);
    return formatter.format(amount);
  }
}

// ==================== FOLDER BUDGETS VIEW ====================

class FolderBudgetsView extends StatelessWidget {
  final Folder folder;

  const FolderBudgetsView({super.key, required this.folder});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FinanceController>();

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(folder.icon, size: 20, color: folder.color),
            const SizedBox(width: 8),
            Text(folder.name),
          ],
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.ellipsis_circle),
          onPressed: () => _showFolderOptions(context),
        ),
      ),
      child: SafeArea(
        child: Obx(() {
          final budgets = controller.getBudgetsByFolder(folder.id);

          if (budgets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    folder.icon,
                    size: 64,
                    color: folder.color.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No budgets in this folder',
                    style: TextStyle(
                      fontSize: 18,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Assign budgets to this folder',
                    style: TextStyle(
                      fontSize: 14,
                      color: CupertinoColors.systemGrey2,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: budgets.length,
            itemBuilder: (context, index) {
              final budget = budgets[index];
              return CustomBudgetCard(budget: budget);
            },
          );
        }),
      ),
    );
  }

  void _showFolderOptions(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Folder Options'),
        actions: [
          CupertinoActionSheetAction(
            child: const Text('Edit Folder'),
            onPressed: () {
              Get.back();
              // TODO: Implement edit functionality
            },
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            child: const Text('Delete Folder'),
            onPressed: () {
              Get.back();
              _showDeleteDialog(context);
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel'),
          onPressed: () => Get.back(),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Folder'),
        content: const Text('Budgets in this folder will not be deleted.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Get.back(),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              final controller = Get.find<FinanceController>();
              controller.deleteFolder(folder.id);
              Get.back();
              Get.back();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ==================== EDIT BUDGET VIEW ====================

class EditBudgetView extends StatefulWidget {
  final Budget budget;

  const EditBudgetView({super.key, required this.budget});

  @override
  State<EditBudgetView> createState() => _EditBudgetViewState();
}

class _EditBudgetViewState extends State<EditBudgetView> {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Edit Budget'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Text('Done'),
          onPressed: () => Get.back(),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Categories',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ...widget.budget.categories.map((category) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: CupertinoColors.secondarySystemBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${category.items.length} items',
                        style: const TextStyle(
                          fontSize: 14,
                          color: CupertinoColors.systemGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            CupertinoButton.filled(
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.add, size: 20),
                  SizedBox(width: 8),
                  Text('Add Category'),
                ],
              ),
              onPressed: () {
                // TODO: Implement add category
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== HELPER EXTENSIONS ====================

extension ListExtension<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}