using System.ComponentModel.DataAnnotations;

namespace ClubManagement.Models
{
    public class DangKy
    {
        [Display(Name = "Mã sinh viên")]
        public string MaSV { get; set; } = string.Empty;
        
        [Display(Name = "Mã môn")]
        public string MaMon { get; set; } = string.Empty;
        
        [Display(Name = "Điểm lần 1")]
        public decimal? Diem1 { get; set; }
        
        [Display(Name = "Điểm lần 2")]
        public decimal? Diem2 { get; set; }
        
        [Display(Name = "Điểm lần 3")]
        public decimal? Diem3 { get; set; }
        
        // Navigation properties
        [Display(Name = "Họ tên sinh viên")]
        public string? HoTenSV { get; set; }
    }
}
