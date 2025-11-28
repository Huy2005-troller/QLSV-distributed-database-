using Microsoft.AspNetCore.Mvc;
using ClubManagement.Data;
using ClubManagement.Models;
using Dapper;

namespace ClubManagement.Controllers
{
    public class TruyVanController : Controller
    {
        private readonly DbContext _dbContext;

        public TruyVanController(DbContext dbContext)
        {
            _dbContext = dbContext;
        }

        public IActionResult Index()
        {
            return View();
        }

        // Truy vấn 1: Khoa của một sinh viên
        public IActionResult Query1()
        {
            return View();
        }

        [HttpPost]
        public async Task<IActionResult> Query1(string maSV)
        {
            using var connection = _dbContext.GetConnection();
            var result = await connection.QueryFirstOrDefaultAsync<string>(@"
                SELECT l.Khoa
                FROM vw_SinhVien_Global s
                JOIN vw_Lop_Global l ON s.MaLop = l.MaLop
                WHERE s.MaSV = @MaSV",
                new { MaSV = maSV });
            
            ViewBag.MaSV = maSV;
            ViewBag.Khoa = result ?? "Không tìm thấy";
            return View();
        }

        // Truy vấn 2: Điểm của sinh viên trong tất cả các môn học
        public IActionResult Query2()
        {
            return View();
        }

        [HttpPost]
        public async Task<IActionResult> Query2(string maSV)
        {
            using var connection = _dbContext.GetConnection();
            var results = await connection.QueryAsync<DangKy>(@"
                SELECT MaMon, Diem1, Diem2, Diem3
                FROM vw_DangKy_Global
                WHERE MaSV = @MaSV",
                new { MaSV = maSV });
            
            ViewBag.MaSV = maSV;
            return View(results);
        }

        // Truy vấn 3: Trung bình điểm cao nhất của mỗi khoa
        public async Task<IActionResult> Query3()
        {
            using var connection = _dbContext.GetConnection();
            var results = await connection.QueryAsync<DiemTrungBinhCaoNhatViewModel>(@"
                WITH DiemTB AS (
                    SELECT 
                        s.MaSV, 
                        s.HoTen, 
                        l.Khoa,
                        AVG((ISNULL(d.Diem1,0) + ISNULL(d.Diem2,0) + ISNULL(d.Diem3,0)) / 3.0) AS DiemTrungBinh,
                        COUNT(d.MaMon) AS TongSoMon
                    FROM vw_SinhVien_Global s
                    JOIN vw_Lop_Global l ON s.MaLop = l.MaLop
                    JOIN vw_DangKy_Global d ON s.MaSV = d.MaSV
                    GROUP BY s.MaSV, s.HoTen, l.Khoa
                ),
                MaxDiemKhoa AS (
                    SELECT Khoa, MAX(DiemTrungBinh) AS MaxDiem
                    FROM DiemTB
                    GROUP BY Khoa
                )
                SELECT t.Khoa, t.MaSV, t.HoTen, t.DiemTrungBinh, t.TongSoMon
                FROM DiemTB t
                JOIN MaxDiemKhoa m ON t.Khoa = m.Khoa AND t.DiemTrungBinh = m.MaxDiem
                ORDER BY t.Khoa");
            
            return View(results);
        }
    }
}
