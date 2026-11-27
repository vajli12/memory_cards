import 'package:flutter/material.dart';
import '../utils/notification_service.dart';
import '../utils/theme_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _enabled = false;
  TimeOfDay _time = const TimeOfDay(hour: 20, minute: 0);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await loadReminderSettings();
    if (!mounted) return;
    setState(() {
      _enabled = s.enabled;
      _time = s.time;
      _loading = false;
    });
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _toggle(bool value) async {
    try {
      if (value) {
        final allowed = await requestNotificationPermission();
        if (!allowed) {
          _showMessage('Notifications are blocked. Allow them in the phone settings.');
          return;
        }
        await scheduleDailyReminder(_time);
      } else {
        await cancelDailyReminder();
      }
      await saveReminderSettings(value, _time);
      if (!mounted) return;
      setState(() => _enabled = value);
    } catch (e) {
      _showMessage('Could not change the reminder: $e');
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked == null) return;
    try {
      if (_enabled) {
        await scheduleDailyReminder(picked);
      }
      await saveReminderSettings(_enabled, picked);
      if (!mounted) return;
      setState(() => _time = picked);
    } catch (e) {
      _showMessage('Could not change the time: $e');
    }
  }

  Future<void> _sendTest() async {
    try {
      final allowed = await requestNotificationPermission();
      if (!allowed) {
        _showMessage('Notifications are blocked. Allow them in the phone settings.');
        return;
      }
      await showTestNotification();
    } catch (e) {
      _showMessage('Test failed: $e');
    }
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        children: [
          _sectionTitle('Appearance'),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Theme'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('System'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('Dark'),
                  ),
                ],
                selected: {themeModeNotifier.value},
                onSelectionChanged: (selection) async {
                  await setThemeMode(selection.first);
                  if (!mounted) return;
                  setState(() {});
                },
              ),
            ),
          ),
          const Divider(),
          _sectionTitle('Reminder'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Daily reminder'),
            subtitle: const Text('Get a notification to add a memory'),
            value: _enabled,
            onChanged: _toggle,
          ),
          ListTile(
            enabled: _enabled,
            leading: const Icon(Icons.access_time),
            title: const Text('Reminder time'),
            subtitle: Text(_time.format(context)),
            onTap: _enabled ? _pickTime : null,
          ),
          ListTile(
            leading: const Icon(Icons.notification_add_outlined),
            title: const Text('Send test notification'),
            subtitle: const Text('Check that notifications work on this phone'),
            onTap: _sendTest,
          ),
          const Divider(),
          _sectionTitle('About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Memory Cards'),
            subtitle: Text('Version 1.0'),
          ),
          ListTile(
            leading: const Icon(Icons.schedule_send_outlined),
            title: const Text('Schedule test in 1 minute'),
            subtitle: const Text('Then close the app and wait'),
            onTap: () async {
              try {
                final allowed = await requestNotificationPermission();
                if (!allowed) {
                  _showMessage('Notifications are blocked. Allow them in the phone settings.');
                  return;
                }
                await scheduleTestInOneMinute();
                final count = await pendingNotificationCount();
                _showMessage('Scheduled. Waiting notifications: $count');
              } catch (e) {
                _showMessage('Schedule failed: $e');
              }
            },
          ),
        ],
      ),
    );
  }
}