import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Models ───────────────────────────────────────────────────────────────

enum TaskPriority { low, medium, high }
enum TaskCategory { home, shopping, work, health, personal, other }

class Task {
  String id;
  String userId;
  String title;
  String description;
  bool completed;
  TaskPriority priority;
  TaskCategory category;
  DateTime? dueDate;
  DateTime createdAt;

  Task({
    required this.id,
    required this.userId,
    required this.title,
    this.description = '',
    this.completed = false,
    this.priority = TaskPriority.medium,
    this.category = TaskCategory.home,
    this.dueDate,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'description': description,
        'completed': completed,
        'priority': priority.index,
        'category': category.index,
        'dueDate': dueDate?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'],
        userId: j['userId'],
        title: j['title'],
        description: j['description'] ?? '',
        completed: j['completed'] ?? false,
        priority: TaskPriority.values[j['priority'] ?? 1],
        category: TaskCategory.values[j['category'] ?? 0],
        dueDate: j['dueDate'] != null ? DateTime.parse(j['dueDate']) : null,
        createdAt: DateTime.parse(j['createdAt']),
      );

  Task copyWith({
    String? title,
    String? description,
    bool? completed,
    TaskPriority? priority,
    TaskCategory? category,
    DateTime? dueDate,
  }) =>
      Task(
        id: id,
        userId: userId,
        title: title ?? this.title,
        description: description ?? this.description,
        completed: completed ?? this.completed,
        priority: priority ?? this.priority,
        category: category ?? this.category,
        dueDate: dueDate ?? this.dueDate,
        createdAt: createdAt,
      );
}

class ShoppingItem {
  String id;
  String userId;
  String name;
  String category;
  int quantity;
  bool purchased;
  DateTime createdAt;

  ShoppingItem({
    required this.id,
    required this.userId,
    required this.name,
    this.category = 'General',
    this.quantity = 1,
    this.purchased = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'name': name,
        'category': category,
        'quantity': quantity,
        'purchased': purchased,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ShoppingItem.fromJson(Map<String, dynamic> j) => ShoppingItem(
        id: j['id'],
        userId: j['userId'],
        name: j['name'],
        category: j['category'] ?? 'General',
        quantity: j['quantity'] ?? 1,
        purchased: j['purchased'] ?? false,
        createdAt: DateTime.parse(j['createdAt']),
      );
}

class Recipe {
  String id;
  String userId;
  String title;
  String category;
  String ingredients;
  String steps;
  String? imageBase64;
  DateTime createdAt;

  Recipe({
    required this.id,
    required this.userId,
    required this.title,
    this.category = 'General',
    this.ingredients = '',
    this.steps = '',
    this.imageBase64,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'category': category,
        'ingredients': ingredients,
        'steps': steps,
        'imageBase64': imageBase64,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Recipe.fromJson(Map<String, dynamic> j) => Recipe(
        id: j['id'],
        userId: j['userId'],
        title: j['title'],
        category: j['category'] ?? 'General',
        ingredients: j['ingredients'] ?? '',
        steps: j['steps'] ?? '',
        imageBase64: j['imageBase64'],
        createdAt: DateTime.parse(j['createdAt']),
      );
}

class Bill {
  String id;
  String userId;
  String concept;
  double amount;
  String category;
  String type; // 'factura', 'gasto', 'mensualidad'
  String? vendor;
  String? notes;
  String? imageBase64;
  DateTime date;
  DateTime createdAt;

  Bill({
    required this.id,
    required this.userId,
    required this.concept,
    required this.amount,
    this.category = 'General',
    this.type = 'gasto',
    this.vendor,
    this.notes,
    this.imageBase64,
    required this.date,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'concept': concept,
        'amount': amount,
        'category': category,
        'type': type,
        'vendor': vendor,
        'notes': notes,
        'imageBase64': imageBase64,
        'date': date.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Bill.fromJson(Map<String, dynamic> j) => Bill(
        id: j['id'],
        userId: j['userId'],
        concept: j['concept'],
        amount: (j['amount'] as num).toDouble(),
        category: j['category'] ?? 'General',
        type: j['type'] ?? 'gasto',
        vendor: j['vendor'],
        notes: j['notes'],
        imageBase64: j['imageBase64'],
        date: DateTime.parse(j['date']),
        createdAt: DateTime.parse(j['createdAt']),
      );
}

class CalendarEvent {
  String id;
  String userId;
  String title;
  String description;
  DateTime date;
  String color;
  DateTime createdAt;

  CalendarEvent({
    required this.id,
    required this.userId,
    required this.title,
    this.description = '',
    required this.date,
    this.color = '#3d5af1',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'description': description,
        'date': date.toIso8601String(),
        'color': color,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CalendarEvent.fromJson(Map<String, dynamic> j) => CalendarEvent(
        id: j['id'],
        userId: j['userId'],
        title: j['title'],
        description: j['description'] ?? '',
        date: DateTime.parse(j['date']),
        color: j['color'] ?? '#3d5af1',
        createdAt: DateTime.parse(j['createdAt']),
      );

  Color get colorValue =>
      Color(int.parse(color.replaceFirst('#', '0xFF')));
}

// ─── DataService ─────────────────────────────────────────────────────────

class DataService extends ChangeNotifier {
  static const _keyTasks = 'hf_tasks';
  static const _keyShopping = 'hf_shopping';
  static const _keyRecipes = 'hf_recipes';
  static const _keyBills = 'hf_bills';
  static const _keyEvents = 'hf_events';

  List<Task> _tasks = [];
  List<ShoppingItem> _shopping = [];
  List<Recipe> _recipes = [];
  List<Bill> _bills = [];
  List<CalendarEvent> _events = [];

  List<Task> get tasks => _tasks;
  List<ShoppingItem> get shopping => _shopping;
  List<Recipe> get recipes => _recipes;
  List<Bill> get bills => _bills;
  List<CalendarEvent> get events => _events;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _loadList<Task>(prefs, _keyTasks, Task.fromJson, (l) => _tasks = l);
    _loadList<ShoppingItem>(prefs, _keyShopping, ShoppingItem.fromJson, (l) => _shopping = l);
    _loadList<Recipe>(prefs, _keyRecipes, Recipe.fromJson, (l) => _recipes = l);
    _loadList<Bill>(prefs, _keyBills, Bill.fromJson, (l) => _bills = l);
    _loadList<CalendarEvent>(prefs, _keyEvents, CalendarEvent.fromJson, (l) => _events = l);
    notifyListeners();
  }

  void _loadList<T>(SharedPreferences prefs, String key, T Function(Map<String, dynamic>) fromJson, void Function(List<T>) setter) {
    final raw = prefs.getString(key);
    if (raw != null) {
      final list = (jsonDecode(raw) as List).map((e) => fromJson(e as Map<String, dynamic>)).toList();
      setter(list);
    }
  }

  Future<void> _save(SharedPreferences prefs, String key, List items) async {
    await prefs.setString(key, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  // ─── Tasks ───
  Future<void> addTask(Task task) async {
    _tasks.add(task);
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs, _keyTasks, _tasks);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx != -1) {
      _tasks[idx] = task;
      final prefs = await SharedPreferences.getInstance();
      await _save(prefs, _keyTasks, _tasks);
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs, _keyTasks, _tasks);
    notifyListeners();
  }

  Future<void> toggleTask(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _tasks[idx] = _tasks[idx].copyWith(completed: !_tasks[idx].completed);
      final prefs = await SharedPreferences.getInstance();
      await _save(prefs, _keyTasks, _tasks);
      notifyListeners();
    }
  }

  // ─── Shopping ───
  Future<void> addShoppingItem(ShoppingItem item) async {
    _shopping.add(item);
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs, _keyShopping, _shopping);
    notifyListeners();
  }

  Future<void> updateShoppingItem(ShoppingItem item) async {
    final idx = _shopping.indexWhere((s) => s.id == item.id);
    if (idx != -1) {
      _shopping[idx] = item;
      final prefs = await SharedPreferences.getInstance();
      await _save(prefs, _keyShopping, _shopping);
      notifyListeners();
    }
  }

  Future<void> deleteShoppingItem(String id) async {
    _shopping.removeWhere((s) => s.id == id);
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs, _keyShopping, _shopping);
    notifyListeners();
  }

  Future<void> toggleShoppingItem(String id) async {
    final idx = _shopping.indexWhere((s) => s.id == id);
    if (idx != -1) {
      _shopping[idx] = ShoppingItem(
        id: _shopping[idx].id,
        userId: _shopping[idx].userId,
        name: _shopping[idx].name,
        category: _shopping[idx].category,
        quantity: _shopping[idx].quantity,
        purchased: !_shopping[idx].purchased,
        createdAt: _shopping[idx].createdAt,
      );
      final prefs = await SharedPreferences.getInstance();
      await _save(prefs, _keyShopping, _shopping);
      notifyListeners();
    }
  }

  Future<void> clearPurchased() async {
    _shopping.removeWhere((s) => s.purchased);
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs, _keyShopping, _shopping);
    notifyListeners();
  }

  // ─── Recipes ───
  Future<void> addRecipe(Recipe recipe) async {
    _recipes.add(recipe);
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs, _keyRecipes, _recipes);
    notifyListeners();
  }

  Future<void> updateRecipe(Recipe recipe) async {
    final idx = _recipes.indexWhere((r) => r.id == recipe.id);
    if (idx != -1) {
      _recipes[idx] = recipe;
      final prefs = await SharedPreferences.getInstance();
      await _save(prefs, _keyRecipes, _recipes);
      notifyListeners();
    }
  }

  Future<void> deleteRecipe(String id) async {
    _recipes.removeWhere((r) => r.id == id);
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs, _keyRecipes, _recipes);
    notifyListeners();
  }

  // ─── Bills ───
  Future<void> addBill(Bill bill) async {
    _bills.add(bill);
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs, _keyBills, _bills);
    notifyListeners();
  }

  Future<void> updateBill(Bill bill) async {
    final idx = _bills.indexWhere((b) => b.id == bill.id);
    if (idx != -1) {
      _bills[idx] = bill;
      final prefs = await SharedPreferences.getInstance();
      await _save(prefs, _keyBills, _bills);
      notifyListeners();
    }
  }

  Future<void> deleteBill(String id) async {
    _bills.removeWhere((b) => b.id == id);
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs, _keyBills, _bills);
    notifyListeners();
  }

  // ─── Events ───
  Future<void> addEvent(CalendarEvent event) async {
    _events.add(event);
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs, _keyEvents, _events);
    notifyListeners();
  }

  Future<void> updateEvent(CalendarEvent event) async {
    final idx = _events.indexWhere((e) => e.id == event.id);
    if (idx != -1) {
      _events[idx] = event;
      final prefs = await SharedPreferences.getInstance();
      await _save(prefs, _keyEvents, _events);
      notifyListeners();
    }
  }

  Future<void> deleteEvent(String id) async {
    _events.removeWhere((e) => e.id == id);
    final prefs = await SharedPreferences.getInstance();
    await _save(prefs, _keyEvents, _events);
    notifyListeners();
  }

  List<CalendarEvent> eventsForDay(DateTime day) {
    return _events.where((e) =>
        e.date.year == day.year &&
        e.date.month == day.month &&
        e.date.day == day.day).toList();
  }

  // ─── Stats helpers ───
  double get totalBillsThisMonth {
    final now = DateTime.now();
    return _bills
        .where((b) => b.date.year == now.year && b.date.month == now.month)
        .fold(0.0, (sum, b) => sum + b.amount);
  }

  int get pendingTasks => _tasks.where((t) => !t.completed).length;
  int get completedTasks => _tasks.where((t) => t.completed).length;
}
