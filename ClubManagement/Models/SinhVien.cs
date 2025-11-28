namespace ClubManagement.Models
{
    public class SinhVien
    {
        public string MaSV { get; set; } = string.Empty;
        public string HoTen { get; set; } = string.Empty;
        public string Phai { get; set; } = string.Empty;
        public DateTime NgaySinh { get; set; }
        public string MaLop { get; set; } = string.Empty;
        public decimal? HocBong { get; set; }
        
        // Navigation property
        public string? TenLop { get; set; }
        public string? Khoa { get; set; }
    }
}
