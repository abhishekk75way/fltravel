import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../models/trip.dart';
import '../../providers/trip_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';

class AddTripScreen extends StatefulWidget {
  final Trip? trip;
  const AddTripScreen({super.key, this.trip});

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _destinationController = TextEditingController();
  final _budgetController = TextEditingController();
  final _participantController = TextEditingController();

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));
  String _selectedCurrency = 'INR';
  List<String> _participants = ['Me'];

  @override
  void initState() {
    super.initState();
    if (widget.trip != null) {
      _nameController.text = widget.trip!.name;
      _destinationController.text = widget.trip!.destination;
      _budgetController.text = widget.trip!.budget.toString();
      _selectedCurrency = widget.trip!.currency;
      _startDate = widget.trip!.startDate;
      _endDate = widget.trip!.endDate;
      _participants = List.from(widget.trip!.participants);
    }
  }

  final List<String> _currencies = [
    'USD',
    'EUR',
    'GBP',
    'INR',
    'JPY',
    'AUD',
    'CAD',
  ];

  void _addParticipant() {
    final name = _participantController.text.trim();
    if (name.isEmpty) {
      AppUtils.showSnackBar(context, 'Please enter a name', isError: true);
      return;
    }
    if (_participants.contains(name)) {
      AppUtils.showSnackBar(
        context,
        'This person is already added',
        isError: true,
      );
      return;
    }
    setState(() {
      _participants.add(name);
      _participantController.clear();
    });
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cardBg,
      appBar: AppBar(
        title: Text(
          widget.trip == null ? 'Start Adventure' : 'Edit Journey',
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
              _buildSectionTitle('Trip Details'),
              const SizedBox(height: 16),
              _buildModernField(
                controller: _nameController,
                label: 'Trip Name',
                hint: 'e.g. Paris Getaway',
                icon: Icons.title,
                validator: (v) => v!.isEmpty ? 'Give your trip a name' : null,
              ),
              const SizedBox(height: 20),
              _buildModernField(
                controller: _destinationController,
                label: 'Destination',
                hint: 'e.g. Paris, France',
                icon: Icons.location_on_outlined,
                validator: (v) => v!.isEmpty ? 'Where are you going?' : null,
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('Budget & Currency'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildModernField(
                      controller: _budgetController,
                      label: 'Total Budget',
                      hint: '0.00',
                      icon: Icons.account_balance_wallet_outlined,
                      keyboardType: TextInputType.number,
                      validator: AppUtils.validateBudget,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: AppStyles.inputRadius,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Center(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCurrency,
                            items: _currencies
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(
                                      c,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedCurrency = v!),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('Dates'),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _selectDateRange,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: AppStyles.inputRadius,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '${DateFormat('MMM d').format(_startDate)} — ${DateFormat('MMM d, y').format(_endDate)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textMain,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('Participants'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildModernField(
                      controller: _participantController,
                      label: 'Add Member',
                      hint: 'Enter name',
                      icon: Icons.person_add_alt_1_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _addParticipant,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppStyles.inputRadius,
                      ),
                    ),
                    child: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _participants.map((p) {
                  return Chip(
                    label: Text(
                      p,
                      style: TextStyle(
                        color: p == 'Me' ? Colors.white : AppColors.textMain,
                      ),
                    ),
                    backgroundColor: p == 'Me'
                        ? AppColors.primary
                        : AppColors.background,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    deleteIcon: p == 'Me'
                        ? null
                        : const Icon(Icons.close, size: 16),
                    onDeleted: p == 'Me'
                        ? null
                        : () => setState(() => _participants.remove(p)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide.none,
                  );
                }).toList(),
              ),
              const SizedBox(height: 60),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveTrip,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppStyles.cardRadius,
                    ),
                  ),
                  child: Text(
                    widget.trip == null ? 'Confirm Journey' : 'Update Journey',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title.toUpperCase(), style: AppStyles.labelSmall);
  }

  Widget _buildModernField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.accent),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: AppStyles.inputRadius,
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  void _saveTrip() {
    final state = _formKey.currentState;
    if (state != null && state.validate()) {
      try {
        final dateError = AppUtils.validateDateRange(_startDate, _endDate);
        if (dateError != null) {
          AppUtils.showSnackBar(context, dateError, isError: true);
          return;
        }

        final trip = Trip(
          id: widget.trip?.id ?? const Uuid().v4(),
          name: _nameController.text.trim(),
          destination: _destinationController.text.trim(),
          startDate: _startDate,
          endDate: _endDate,
          budget: double.parse(_budgetController.text),
          currency: _selectedCurrency,
          participants: _participants,
        );

        if (widget.trip == null) {
          context.read<TripProvider>().addTrip(trip);
          AppUtils.showSnackBar(context, 'Trip created successfully!');
        } else {
          context.read<TripProvider>().updateTrip(trip);
          AppUtils.showSnackBar(context, 'Trip updated successfully!');
        }
        Navigator.pop(context);
      } catch (e) {
        AppUtils.showSnackBar(
          context,
          'Failed to save trip. Please check your inputs.',
          isError: true,
        );
      }
    }
  }
}
