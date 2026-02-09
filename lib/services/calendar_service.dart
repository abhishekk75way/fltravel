import 'package:device_calendar/device_calendar.dart';

class CalendarService {
  final _plugin = DeviceCalendarPlugin();

  Future<void> addEvent({
    required String title,
    required TZDateTime start,
    required TZDateTime end,
  }) async {
    final calendars = await _plugin.retrieveCalendars();
    final calendarId = calendars.data!.first.id;

    final event = Event(calendarId, title: title, start: start, end: end);

    await _plugin.createOrUpdateEvent(event);
  }
}
