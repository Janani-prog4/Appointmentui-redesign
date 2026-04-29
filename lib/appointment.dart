import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:medicall_exhibitor/Constants/styles.dart';
import 'package:provider/provider.dart';
import '../../../Constants/app_color.dart';
import '../../../Constants/spacing.dart';
import '../../../Utils/Identity/identity.dart';
import '../../../Utils/Widgets/alertBox.dart';
import '../../../Utils/Widgets/select_time.dart';
import '../../../Utils/Widgets/shimmer.dart';
import '../../Controllers/appointment_provider.dart';
import '../../Controllers/auth_provider.dart';
import '../../Controllers/local_data.dart';
import '../My_History/history.dart';
import '../My_Profile/profile.dart';
import '../Products/products.dart';
import '../popup_menu.dart';

class Appointment extends StatefulWidget {
  const Appointment({super.key});

  @override
  State<Appointment> createState() => _AppointmentState();
}

class _AppointmentState extends State<Appointment> {
  final profileLogo = GetStorage().read("profileData") != ''
      ? GetStorage().read("profileData")
      : '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.bgColor,
      body: Consumer<LocalDataProvider>(
        builder: (context, localData, child) => FutureBuilder(
          future: Provider.of<AppointmentProvider>(
            context,
            listen: false,
          ).appointmentData(localData.eventId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            var appointments = snapshot.data['data'];

            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                const SizedBox(height: 30),

                /// HEADER
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.grey[200],
                      child:
                          (profileLogo != null &&
                              profileLogo['data'] != null &&
                              profileLogo['data']['logo'] != '')
                          ? ClipOval(
                              child: Image.network(
                                profileLogo['data']['logo'],
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Icon(Icons.person),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Appointments",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    CustomTextWidget(),
                    CustomPopupMenu(),
                  ],
                ),

                const SizedBox(height: 10),

                /// EVENT TITLE
                Center(
                  child: Text(
                    appointments[0]['event_title'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                /// LIST
                ...appointments.map<Widget>((data) {
                  return AppointmentCardNew(data: data, localData: localData);
                }).toList(),
              ],
            );
          },
        ),
      ),
    );
  }
}

class AppointmentCardNew extends StatefulWidget {
  final dynamic data;
  final LocalDataProvider localData;

  const AppointmentCardNew({
    super.key,
    required this.data,
    required this.localData,
  });

  @override
  State<AppointmentCardNew> createState() => _AppointmentCardNewState();
}

class _AppointmentCardNewState extends State<AppointmentCardNew> {
  bool isExpanded = false;

  Color getStatusColor(String status) {
    switch (status) {
      case 'Scheduled':
        return const Color(0xFF2095F2);
      case 'Completed':
      case 'Confirmed':
        return const Color(0xFF77C583);
      case 'Cancelled':
      case 'No-show':
        return const Color(0xFFFE3580);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          /// TOP ROW
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.grey[200],
                backgroundImage: data['visitor_logo'] != ''
                    ? NetworkImage(data['visitor_logo'])
                    : null,
                child: data['visitor_logo'] == ''
                    ? const Icon(Icons.person)
                    : null,
              ),
              const SizedBox(width: 12),

              /// NAME + DATE
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['visitor_name'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDF2F7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_today, size: 14),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              data['scheduled_on'],
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              /// STATUS CHIP
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: getStatusColor(data['status']),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  data['status'].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(),

          /// ACTION BUTTONS (OLD LOGIC KEPT)
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.check_circle, color: Colors.green),
                onPressed: () {
                  _showCommentDialog(
                    context,
                    data['event_id'],
                    data['appointment_id'],
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.calendar_month, color: Colors.purple),
                onPressed: () async {
                  var dates = await Provider.of<AppointmentProvider>(
                    context,
                    listen: false,
                  ).eventDates(widget.localData.eventId);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NumberPage(
                        eventId: data['event_id'],
                        appointmentId: data['appointment_id'],
                        eventDates: dates['data']['event_dates'],
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.cancel, color: Colors.red),
                onPressed: () {
                  showDialogBox(
                    context,
                    'Confirm Action',
                    'Cancel appointment?',
                    data['event_id'],
                    data['appointment_id'],
                    'cancelled',
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.person_off, color: Colors.orange),
                onPressed: () {
                  showDialogBox(
                    context,
                    'Confirm Action',
                    'No Show?',
                    data['event_id'],
                    data['appointment_id'],
                    'no-show',
                  );
                },
              ),
              const Spacer(),

              /// EXPAND BUTTON
              GestureDetector(
                onTap: () {
                  setState(() => isExpanded = !isExpanded);
                },
                child: AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: const Icon(Icons.expand_more),
                ),
              ),
            ],
          ),

          /// EXPAND CONTENT
          AnimatedCrossFade(
            firstChild: const SizedBox(),
            secondChild: Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                data['notes'] != "" ? data['notes'] : "No details available",
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }
}
