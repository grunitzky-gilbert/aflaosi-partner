import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class AlarmManager{
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  AlarmManager(this._flutterLocalNotificationsPlugin);
  Future<void> scheduleAlarm(String title,String body,DateTime scheduledTime) async{
    var androidPlatformChannelSpecifies=AndroidNotificationDetails(
      'alarm_notification',
      'This channel is used for alarm notification',
      importance: Importance.max,
      priority: Priority.high
    );
    //var iOSPlatformChannelSpecifics=IOSNotificationDetails();
    var platformChannelSpecifics=NotificationDetails(
      android:androidPlatformChannelSpecifies,
    );
    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id: 0,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledTime, tz.local),
        notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('aflaosi_general', 'aflaosi partners',importance: Importance.max,
            priority: Priority.high,),
    ),
         androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // The 'androidScheduleMode'


    );
  }
}