import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../models/expense.dart';
import '../../models/trip.dart';
import '../../providers/trip_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../services/currency_service.dart';

class AddExpenseScreen extends StatefulWidget {
  final Trip trip;
  final Expense? expense;
  const AddExpenseScreen({super.key, required this.trip, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  String _selectedCategory = 'Food';
  DateTime _selectedDate = DateTime.now();
  String? _receiptPath;
  late String _paidBy;
  late Map<String, bool> _splitWith;
  late String _selectedCurrency;

  @override
  void initState() {
    super.initState();
    _selectedCurrency = widget.trip.currency;

    if (widget.expense != null) {
      _amountController.text = widget.expense!.amount.toStringAsFixed(2);
      _selectedCategory = widget.expense!.category;
      _selectedDate = widget.expense!.date;
      _receiptPath = widget.expense!.receiptPath;
      _paidBy = widget.expense!.paidBy;
      _splitWith = {
        for (var p in widget.trip.participants)
          p: widget.expense!.splitWith.containsKey(p),
      };
    } else {
      _paidBy = widget.trip.participants.first;
      _splitWith = {for (var p in widget.trip.participants) p: true};
    }
  }

  final List<String> _categories = [
    'Food',
    'Transport',
    'Stay',
    'Activity',
    'Shopping',
    'Misc',
  ];

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _receiptPath = pickedFile.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cardBg,
      appBar: AppBar(
        title: Text(
          widget.expense == null ? 'Add Expense' : 'Edit Expense',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCurrency,
                      items: CurrencyService.supportedCurrencies
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(
                                c,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedCurrency = val);
                        }
                      },
                      isDense: true,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textMain,
                ),
                textAlign: TextAlign.center,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixText:
                      '${CurrencyService.formatCurrency(
                        0,
                        _selectedCurrency,
                      ).replaceAll(RegExp(r'[0-9.,]'), '').trim()} ',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: '0.00',
                  hintStyle: TextStyle(color: Colors.grey.shade200),
                  fillColor: Colors.transparent,
                ),
                validator: AppUtils.validateAmount,
              ),
              if (_selectedCurrency != widget.trip.currency &&
                  _amountController.text.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Center(
                    child: Text(
                      '≈ ${CurrencyService.formatCurrency(CurrencyService.convert(amount: double.tryParse(_amountController.text) ?? 0, fromCurrency: _selectedCurrency, toCurrency: widget.trip.currency), widget.trip.currency)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 32),
              _buildSectionTitle('Classification'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: _fieldDecoration(
                  'Category',
                  Icons.category_outlined,
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: widget.trip.startDate,
                    lastDate: widget.trip.endDate,
                  );
                  if (date != null) setState(() => _selectedDate = date);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: AppStyles.inputRadius,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        color: AppColors.accent,
                        size: 20,
                      ),
                      const SizedBox(width: 16),
                      Text(
                        DateFormat('MMM d, yyyy').format(_selectedDate),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: AppColors.textLight,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('Receipt'),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: _receiptPath == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.camera_alt_outlined,
                              size: 40,
                              color: AppColors.accent.withOpacity(0.3),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Capture Receipt',
                              style: TextStyle(
                                color: AppColors.textLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(
                            File(_receiptPath!),
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('Splitting'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _paidBy,
                decoration: _fieldDecoration('Paid By', Icons.person_outline),
                items: widget.trip.participants
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) => setState(() => _paidBy = v!),
              ),
              const SizedBox(height: 16),
              ...widget.trip.participants.map((p) {
                return CheckboxListTile(
                  title: Text(
                    p,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  value: _splitWith[p],
                  activeColor: AppColors.primary,
                  checkboxShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  onChanged: (v) => setState(() => _splitWith[p] = v!),
                );
              }),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveExpense,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppStyles.cardRadius,
                    ),
                  ),
                  child: Text(
                    widget.expense == null ? 'Add Expense' : 'Update Expense',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.accent),
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: AppStyles.inputRadius,
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title.toUpperCase(), style: AppStyles.labelSmall);
  }

  void _saveExpense() {
    final state = _formKey.currentState;
    if (state != null && state.validate()) {
      try {
        if (!AppUtils.isWithinRange(
          _selectedDate,
          widget.trip.startDate,
          widget.trip.endDate,
        )) {
          AppUtils.showSnackBar(
            context,
            'Expense date must be within trip dates',
            isError: true,
          );
          return;
        }

        var amount = double.tryParse(_amountController.text) ?? 0.0;

        if (_selectedCurrency != widget.trip.currency) {
          amount = CurrencyService.convert(
            amount: amount,
            fromCurrency: _selectedCurrency,
            toCurrency: widget.trip.currency,
          );
        }
        final selected = _splitWith.entries
            .where((e) => e.value)
            .map((e) => e.key)
            .toList();
        if (selected.isEmpty) {
          AppUtils.showSnackBar(
            context,
            'Select at least one person to split with',
            isError: true,
          );
          return;
        }
        final splitMap = {for (var p in selected) p: amount / selected.length};
        final expense = Expense(
          id: widget.expense?.id ?? const Uuid().v4(),
          tripId: widget.trip.id,
          category: _selectedCategory,
          amount: amount,
          date: _selectedDate,
          receiptPath: _receiptPath,
          paidBy: _paidBy,
          splitWith: splitMap,
        );

        if (widget.expense == null) {
          context.read<TripProvider>().addExpense(expense);
          AppUtils.showSnackBar(context, 'Expense added successfully!');
        } else {
          context.read<TripProvider>().updateExpense(expense);
          AppUtils.showSnackBar(context, 'Expense updated successfully!');
        }

        _checkBudgetAndAlert();

        Navigator.pop(context);
      } catch (e) {
        AppUtils.showSnackBar(
          context,
          'Failed to save expense. Please try again.',
          isError: true,
        );
      }
    }
  }

  void _checkBudgetAndAlert() {
    final provider = context.read<TripProvider>();
    final totalExpenses = provider.totalExpense(widget.trip.id);
    final budget = widget.trip.budget;

    if (budget > 0) {
      final percentageUsed = (totalExpenses / budget) * 100;

      if (totalExpenses > budget) {
        final overspent = totalExpenses - budget;
        AppUtils.showSnackBar(
          context,
          'Budget exceeded by ${widget.trip.currency} ${overspent.toStringAsFixed(2)}!',
          isError: true,
        );
      } else if (percentageUsed >= 90) {
        final remaining = budget - totalExpenses;
        AppUtils.showSnackBar(
          context,
          'Budget alert: Only ${widget.trip.currency} ${remaining.toStringAsFixed(2)} remaining!',
          isError: true,
        );
      } else if (percentageUsed >= 75) {
        final remaining = budget - totalExpenses;
        AppUtils.showSnackBar(
          context,
          'Budget notice: ${widget.trip.currency} ${remaining.toStringAsFixed(2)} remaining (${percentageUsed.toStringAsFixed(0)}% used)',
        );
      }
    }
  }
}
