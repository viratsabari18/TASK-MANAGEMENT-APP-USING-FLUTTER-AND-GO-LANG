import 'package:flutter/material.dart';

import 'package:attendance_app/providers/attendance_provider.dart';
import 'package:attendance_app/widgets/attendance_card.dart';
import 'package:attendance_app/utils/constants.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';


class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              attendanceProvider.loadTodayAttendance();
              attendanceProvider.loadAttendanceHistory();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await attendanceProvider.loadTodayAttendance();
            await attendanceProvider.loadAttendanceHistory();
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Today's Status Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Today's Status",
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: attendanceProvider.todayAttendance?.isCheckedIn == true
                                  ? AppColors.success.withOpacity(0.1)
                                  : AppColors.warning.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              attendanceProvider.todayAttendance?.isCheckedIn == true
                                  ? 'Present'
                                  : 'Absent',
                              style: GoogleFonts.inter(
                                color: attendanceProvider.todayAttendance?.isCheckedIn == true
                                    ? AppColors.success
                                    : AppColors.warning,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _TimeTile(
                            title: 'Check-in',
                            time: attendanceProvider.todayAttendance?.formattedCheckIn ?? '--:--',
                            icon: Icons.login,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 20),
                          _TimeTile(
                            title: 'Check-out',
                            time: attendanceProvider.todayAttendance?.formattedCheckOut ?? '--:--',
                            icon: Icons.logout,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 20),
                          _TimeTile(
                            title: 'Hours',
                            time: attendanceProvider.todayAttendance?.workingHours ?? '0h 0m',
                            icon: Icons.access_time,
                            color: AppColors.success,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: attendanceProvider.todayAttendance?.isCheckedIn == true
                            ? null
                            : () => attendanceProvider.checkIn(),
                        icon: const Icon(Icons.login),
                        label: Text(
                          attendanceProvider.todayAttendance?.isCheckedIn == true
                              ? 'Already Checked In'
                              : 'Check In',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: attendanceProvider.todayAttendance?.checkOut != null ||
                                attendanceProvider.todayAttendance?.isCheckedIn != true
                            ? null
                            : () => attendanceProvider.checkOut(),
                        icon: const Icon(Icons.logout),
                        label: Text(
                          attendanceProvider.todayAttendance?.checkOut != null
                              ? 'Already Checked Out'
                              : 'Check Out',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // Attendance History
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Attendance History',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    DropdownButton<int>(
                      value: attendanceProvider.historyLimit,
                      items: const [
                        DropdownMenuItem(value: 10, child: Text('Last 10 days')),
                        DropdownMenuItem(value: 30, child: Text('Last 30 days')),
                        DropdownMenuItem(value: 90, child: Text('Last 90 days')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          attendanceProvider.setHistoryLimit(value);
                          attendanceProvider.loadAttendanceHistory();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (attendanceProvider.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (attendanceProvider.attendanceHistory.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.history_outlined,
                          size: 60,
                          color: AppColors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No attendance history yet',
                          style: GoogleFonts.inter(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...attendanceProvider.attendanceHistory
                      .map((attendance) => AttendanceCard(attendance: attendance))
                      .toList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  final String title;
  final String time;
  final IconData icon;
  final Color color;

  const _TimeTile({
    required this.title,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}