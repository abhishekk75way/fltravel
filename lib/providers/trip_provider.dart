import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/trip.dart';
import '../models/expense.dart';
import '../models/trip_item.dart';
import '../models/participant.dart';

class TripProvider extends ChangeNotifier {
  final Box<Trip> tripBox;
  final Box<Expense> expenseBox;
  final Box<TripItem> itineraryBox;
  final Box<Participant> participantBox;

  TripProvider(
    this.tripBox,
    this.expenseBox,
    this.itineraryBox,
    this.participantBox,
  );

  List<Trip> get trips => tripBox.values.toList();

  List<Expense> expensesForTrip(String tripId) =>
      expenseBox.values.where((e) => e.tripId == tripId).toList();

  List<TripItem> itineraryForTrip(String tripId) =>
      itineraryBox.values.where((i) => i.tripId == tripId).toList();

  void addTrip(Trip trip) {
    try {
      tripBox.put(trip.id, trip);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding trip: $e');
      rethrow;
    }
  }

  void updateTrip(Trip trip) {
    try {
      tripBox.put(trip.id, trip);
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating trip: $e');
      rethrow;
    }
  }

  void deleteTrip(String tripId) {
    try {
      tripBox.delete(tripId);

      final relatedExpenses = expenseBox.values
          .where((e) => e.tripId == tripId)
          .toList();
      for (var e in relatedExpenses) {
        e.delete();
      }
      final relatedItinerary = itineraryBox.values
          .where((i) => i.tripId == tripId)
          .toList();
      for (var i in relatedItinerary) {
        i.delete();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting trip: $e');
      rethrow;
    }
  }

  void addExpense(Expense expense) {
    try {
      expenseBox.put(expense.id, expense);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding expense: $e');
      rethrow;
    }
  }

  void updateExpense(Expense expense) {
    try {
      expenseBox.put(expense.id, expense);
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating expense: $e');
      rethrow;
    }
  }

  void deleteExpense(String expenseId) {
    try {
      expenseBox.delete(expenseId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting expense: $e');
      rethrow;
    }
  }

  void addItineraryItem(TripItem item) {
    try {
      itineraryBox.put(item.id, item);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding itinerary item: $e');
      rethrow;
    }
  }

  void updateItineraryItem(TripItem item) {
    try {
      itineraryBox.put(item.id, item);
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating itinerary item: $e');
      rethrow;
    }
  }

  void deleteItineraryItem(String itemId) {
    try {
      itineraryBox.delete(itemId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting itinerary item: $e');
      rethrow;
    }
  }

  double totalExpense(String tripId) {
    return expensesForTrip(tripId).fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<String, double> categoryWiseExpense(String tripId) {
    final expenses = expensesForTrip(tripId);
    final map = <String, double>{};
    for (var e in expenses) {
      map[e.category] = (map[e.category] ?? 0.0) + e.amount;
    }
    return map;
  }

  Map<String, double> settlements(String tripId) {
    final expenses = expensesForTrip(tripId);
    final balances = <String, double>{};

    for (var expense in expenses) {
      balances[expense.paidBy] =
          (balances[expense.paidBy] ?? 0.0) + expense.amount;

      expense.splitWith.forEach((participant, amount) {
        balances[participant] = (balances[participant] ?? 0.0) - amount;
      });
    }
    return balances;
  }

  Map<DateTime, double> dailyExpenses(String tripId) {
    final expenses = expensesForTrip(tripId);
    final map = <DateTime, double>{};
    for (var e in expenses) {
      final date = DateTime(e.date.year, e.date.month, e.date.day);
      map[date] = (map[date] ?? 0.0) + e.amount;
    }
    return map;
  }

  Map<String, double> tripWiseExpenses() {
    final map = <String, double>{};
    for (var trip in trips) {
      map[trip.name] = totalExpense(trip.id);
    }
    return map;
  }
}
