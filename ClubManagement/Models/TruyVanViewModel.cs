namespace ClubManagement.Models
{
    // Form 1: Khoa của sinh viên
    public class KhoaSinhVienViewModel
    {
        public string MaSV { get; set; } = string.Empty;
        public string? Khoa { get; set; }
    }

    // Form 2: Điểm của sinh viên
    public class DiemSinhVienViewModel
    {
        public string MaSV { get; set; } = string.Empty;
        public List<DangKy> DanhSachDiem { get; set; } = new();
    }

    // Form 3: Điểm trung bình cao nhất mỗi khoa
    public class DiemTrungBinhCaoNhatViewModel
    {
        public string Khoa { get; set; } = string.Empty;
        public string MaSV { get; set; } = string.Empty;
        public string HoTen { get; set; } = string.Empty;
        public decimal DiemTrungBinh { get; set; }
        public int TongSoMon { get; set; }
    }
}
