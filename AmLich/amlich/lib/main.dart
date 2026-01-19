import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const LunarCalendarApp());
}

class LunarCalendarApp extends StatelessWidget {
  const LunarCalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lịch Vạn Niên',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE53935), // Màu đỏ truyền thống nhưng hiện đại
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto', // Hoặc font Google như 'Montserrat'
      ),
      home: const CalendarScreen(),
    );
  }
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  // --- MOCK FUNCTION: Thay thế hàm này bằng thư viện lunar_solar_converter ---
  String getLunarDay(DateTime date) {
    // Logic giả lập: Trừ đi 1 tháng và giữ nguyên ngày để demo
    // Thực tế: SolarToLunar(date)
    return "${date.day}/${date.month == 1 ? 12 : date.month - 1}";
  }
  
  String getCanChi(DateTime date) {
    return "Giáp Thìn"; // Cần thuật toán tính Can Chi thực tế
  }
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Lịch Vạn Niên', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: Column(
        children: [
          _buildInfoCard(),
          const SizedBox(height: 10),
          Expanded(child: _buildCalendar()),
        ],
      ),
    );
  }

  // Widget hiển thị thông tin chi tiết ngày đang chọn (Header to)
  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.shade400, Colors.orange.shade300],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Bên trái: Ngày Dương
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEEE', 'vi').format(_selectedDay ?? DateTime.now()).toUpperCase(), // Cần initializeLocaleData('vi')
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              Text(
                "${_selectedDay?.day}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                ),
              ),
              Text(
                "Tháng ${_selectedDay?.month} - ${_selectedDay?.year}",
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
          // Bên phải: Ngày Âm to
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                const Text("ÂM LỊCH", style: TextStyle(color: Colors.white70, fontSize: 10)),
                Text(
                  getLunarDay(_selectedDay ?? DateTime.now()).split('/')[0], // Lấy ngày
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  getCanChi(_selectedDay ?? DateTime.now()),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  // Widget Lịch chính
  Widget _buildCalendar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: TableCalendar(
        locale: 'en_US', // Đổi thành 'vi_VN' nếu đã setup intl
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        calendarFormat: _calendarFormat,
        startingDayOfWeek: StartingDayOfWeek.monday,
        
        // Style Header
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        // Style Days
        calendarStyle: const CalendarStyle(
          outsideDaysVisible: false,
          weekendTextStyle: TextStyle(color: Colors.red),
        ),

        // Logic chọn ngày
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          if (!isSameDay(_selectedDay, selectedDay)) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          }
        },
        onPageChanged: (focusedDay) {
          _focusedDay = focusedDay;
        },

        // CUSTOM BUILDER: Chìa khóa để hiện lịch âm
        calendarBuilders: CalendarBuilders(
          // Builder cho ngày thường
          defaultBuilder: (context, day, focusedDay) {
            return _buildCustomDay(day, isSelected: false, isToday: false);
          },
          // Builder cho ngày đang chọn
          selectedBuilder: (context, day, focusedDay) {
            return _buildCustomDay(day, isSelected: true, isToday: false);
          },
          // Builder cho ngày hôm nay
          todayBuilder: (context, day, focusedDay) {
            return _buildCustomDay(day, isSelected: false, isToday: true);
          },
        ),
      ),
    );
  }

  // Widget Custom cho từng ô ngày
  Widget _buildCustomDay(DateTime day, {required bool isSelected, required bool isToday}) {
    final String lunarText = getLunarDay(day).split('/')[0]; // Chỉ lấy ngày âm
    
    // Màu sắc
    Color bgColor = Colors.transparent;
    Color solarColor = Colors.black87;
    Color lunarColor = Colors.grey;

    if (isSelected) {
      bgColor = const Color(0xFFE53935);
      solarColor = Colors.white;
      lunarColor = Colors.white70;
    } else if (isToday) {
      bgColor = Colors.red.shade50;
      solarColor = Colors.red;
      lunarColor = Colors.red.shade300;
    } else if (day.weekday == DateTime.sunday || day.weekday == DateTime.saturday) {
      solarColor = Colors.red.shade800;
    }

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12), // Bo góc mềm mại
        border: isToday && !isSelected ? Border.all(color: Colors.red.shade200) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ngày Dương
          Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: solarColor,
            ),
          ),
          const SizedBox(height: 2),
          // Ngày Âm (Nhỏ hơn)
          Text(
            lunarText,
            style: TextStyle(
              fontSize: 10,
              color: lunarColor,
            ),
          ),
        ],
      ),
    );
  }
}