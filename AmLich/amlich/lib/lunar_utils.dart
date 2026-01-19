import 'package:lunar_calendar_converter_new/lunar_solar_converter.dart';

class LunarUtils {
  // Mảng hằng số Can - Chi
  static const List<String> CAN = ["Giáp", "Ất", "Bính", "Đinh", "Mậu", "Kỷ", "Canh", "Tân", "Nhâm", "Quý"];
  static const List<String> CHI = ["Tý", "Sửu", "Dần", "Mão", "Thìn", "Tỵ", "Ngọ", "Mùi", "Thân", "Dậu", "Tuất", "Hợi"];

  /// 1. Chuyển Dương lịch sang Âm lịch (Trả về đối tượng Lunar)
  static Lunar convertSolarToLunar(DateTime date) {
    Solar solar = Solar(
      solarYear: date.year,
      solarMonth: date.month,
      solarDay: date.day,
    );
    return LunarSolarConverter.solarToLunar(solar);
  }

  /// 2. Lấy chuỗi ngày âm hiển thị (Ví dụ: "15/08")
  static String getLunarDateString(DateTime date) {
    Lunar lunar = convertSolarToLunar(date);
    return "${lunar.lunarDay}/${lunar.lunarMonth}";
  }

  /// 3. Tính Can Chi của NĂM (Ví dụ: 2024 -> Giáp Thìn)
  static String getYearCanChi(int year) {
    // Thuật toán:
    // Can: (Năm - 4) % 10
    // Chi: (Năm - 4) % 12
    String can = CAN[(year + 6) % 10];
    String chi = CHI[(year + 8) % 12];
    return "$can $chi";
  }

  /// 4. Tính Can Chi của NGÀY (Nâng cao - Dùng thuật toán Julius)
  /// Đây là thuật toán khó nhất để tính xem ngày hôm nay là ngày gì (VD: Ngày Nhâm Tuất)
  static String getDayCanChi(DateTime date) {
    int a = ((14 - date.month) / 12).floor();
    int y = date.year + 4800 - a;
    int m = date.month + 12 * a - 3;
    
    // Công thức tính ngày Julian (JDN)
    int jdn = date.day + ((153 * m + 2) / 5).floor() + 365 * y + (y / 4).floor() - (y / 100).floor() + (y / 400).floor() - 32045;

    // Tính Can ngày: JDN % 10 (Canh=0, Tân=1...) nhưng mảng của ta bắt đầu là Giáp
    // Mapping lại cho khớp mảng CAN bên trên
    // Can tính từ ngày mốc, công thức chuẩn hóa:
    int canIndex = (jdn + 9) % 10; 
    int chiIndex = (jdn + 1) % 12;

    return "${CAN[canIndex]} ${CHI[chiIndex]}";
  }

  /// 5. Helper lấy thông tin đầy đủ cho UI
  static Map<String, String> getFullInfo(DateTime date) {
    Lunar lunar = convertSolarToLunar(date);
    String lunarStr = "${lunar.lunarDay}"; // Ngày âm số to
    String monthStr = "Tháng ${lunar.lunarMonth}"; // Tháng âm
    String yearCanChi = getYearCanChi(lunar.lunarYear!);
    String dayCanChi = getDayCanChi(date);

    return {
      "day": lunarStr,
      "month": monthStr,
      "yearCanChi": yearCanChi,
      "dayCanChi": dayCanChi, // Ví dụ: Ngày Nhâm Tuất
    };
  }
}
