import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:device_calendar/device_calendar.dart';
import '../../models/trip.dart';
import '../../models/trip_item.dart';
import '../../providers/trip_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';

class AddItineraryScreen extends StatefulWidget {
  final Trip trip;
  final TripItem? tripItem;
  const AddItineraryScreen({super.key, required this.trip, this.tripItem});

  @override
  State<AddItineraryScreen> createState() => _AddItineraryScreenState();
}

class _AddItineraryScreenState extends State<AddItineraryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _detailsController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _syncToCalendar = false;

  @override
  void initState() {
    super.initState();
    if (widget.tripItem != null) {
      _titleController.text = widget.tripItem!.title;
      _locationController.text = widget.tripItem!.location;
      _detailsController.text = widget.tripItem!.details;
      _selectedDate = widget.tripItem!.date;
      final timeParts = widget.tripItem!.time.split(':');
      if (timeParts.length == 2) {
        _selectedTime = TimeOfDay(
          hour: int.parse(timeParts[0]),
          minute: int.parse(timeParts[1]),
        );
      }
    } else {
      _selectedDate = widget.trip.startDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cardBg,
      appBar: AppBar(
        title: const Text(
          'New Activity',
          style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white),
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
              _buildSectionTitle('What are we doing?'),
              const SizedBox(height: 16),
              _buildField(
                _titleController,
                'Activity Title',
                Icons.local_activity_outlined,
                hint: 'e.g. Dinner at Eiffel Tower',
                validator: (v) =>
                    AppUtils.validateRequired(v, 'Activity Title'),
              ),
              const SizedBox(height: 20),
              _buildField(
                _locationController,
                'Location',
                Icons.location_on_outlined,
                hint: 'e.g. 7th Heaven, Paris',
                validator: (v) => AppUtils.validateRequired(v, 'Location'),
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('Schedule'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildTile(
                      'Date',
                      DateFormat('MMM d').format(_selectedDate),
                      Icons.calendar_month_outlined,
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: widget.trip.startDate,
                          lastDate: widget.trip.endDate,
                        );
                        if (d != null) setState(() => _selectedDate = d);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTile(
                      'Time',
                      _selectedTime.format(context),
                      Icons.access_time,
                      onTap: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: _selectedTime,
                        );
                        if (t != null) setState(() => _selectedTime = t);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('More Details'),
              const SizedBox(height: 16),
              _buildField(
                _detailsController,
                'Notes/Observations',
                Icons.notes,
                maxLines: 4,
              ),
              const SizedBox(height: 32),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: AppStyles.inputRadius,
                ),
                child: SwitchListTile(
                  title: const Text(
                    'Sync with Calendar',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Add this event to your device calendar',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: _syncToCalendar,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => setState(() => _syncToCalendar = v),
                ),
              ),
              const SizedBox(height: 60),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveItem,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppStyles.cardRadius,
                    ),
                  ),
                  child: const Text(
                    'Add to Schedule',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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

  Widget _buildSectionTitle(String title) {
    return Text(title.toUpperCase(), style: AppStyles.labelSmall);
  }

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    String? hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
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

  Widget _buildTile(
    String label,
    String value,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppStyles.inputRadius,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.textLight),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(icon, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  final DeviceCalendarPlugin _deviceCalendarPlugin = DeviceCalendarPlugin();

  Future<void> _addToCalendar(TripItem item) async {
    try {
      var permissionsGranted = await _deviceCalendarPlugin.hasPermissions();

      debugPrint('Calendar permissions check: ${permissionsGranted.data}');

      if (permissionsGranted.isSuccess && permissionsGranted.data == false) {
        permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
      }

      if (!permissionsGranted.isSuccess) {
        throw Exception('Failed to check calendar permissions');
      }

      if (permissionsGranted.data != true) {
        throw Exception(
          'Calendar permissions not granted. Please enable calendar access in Settings > Privacy > Calendars.',
        );
      }

      final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();

      if (!calendarsResult.isSuccess) {
        throw Exception('Failed to retrieve calendars');
      }

      final calendars = calendarsResult.data;
      if (calendars == null || calendars.isEmpty) {
        throw Exception('No calendars found on device');
      }

      final writableCalendar = calendars.firstWhere(
        (cal) => !(cal.isReadOnly ?? true),
        orElse: () => calendars.first,
      );

      final evDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final event = Event(
        writableCalendar.id,
        title: item.title,
        location: item.location,
        description: item.details,
        start: TZDateTime.from(evDate, local),
        end: TZDateTime.from(evDate.add(const Duration(hours: 1)), local),
      );

      final createResult = await _deviceCalendarPlugin.createOrUpdateEvent(
        event,
      );

      if (createResult == null || !createResult.isSuccess) {
        throw Exception('Failed to create calendar event');
      }
    } catch (e) {
      debugPrint('Calendar sync error: $e');
      rethrow;
    }
  }

  void _saveItem() async {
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
            'Activity date must be within trip dates',
            isError: true,
          );
          return;
        }

        final item = TripItem(
          id: widget.tripItem?.id ?? const Uuid().v4(),
          tripId: widget.trip.id,
          title: _titleController.text.trim(),
          date: _selectedDate,
          time:
              '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
          location: _locationController.text.trim(),
          details: _detailsController.text.trim(),
        );

        if (widget.tripItem == null) {
          context.read<TripProvider>().addItineraryItem(item);
          AppUtils.showSnackBar(context, 'Activity added to schedule!');
        } else {
          context.read<TripProvider>().updateItineraryItem(item);
          AppUtils.showSnackBar(context, 'Activity updated!');
        }

        if (_syncToCalendar) {
          try {
            await _addToCalendar(item);
            AppUtils.showSnackBar(context, 'Activity synced to calendar!');
          } catch (e) {
            String errorMessage = 'Calendar sync failed.';
            final errorString = e.toString();

            if (errorString.contains('Settings > Privacy > Calendars')) {
              errorMessage = errorString.replaceAll('Exception: ', '');
            } else if (errorString.contains('permissions')) {
              errorMessage =
                  'Please enable calendar access in device Settings.';
            } else if (errorString.contains('No calendars found')) {
              errorMessage = 'No calendars found on device.';
            }

            AppUtils.showSnackBar(context, errorMessage, isError: true);
          }
        }
        Navigator.pop(context);
      } catch (e) {
        AppUtils.showSnackBar(
          context,
          'Failed to save activity. Please check your inputs.',
          isError: true,
        );
      }
    }
  }
}
