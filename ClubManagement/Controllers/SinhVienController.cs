using Microsoft.AspNetCore.Mvc;
using ClubManagement.Data;
using ClubManagement.Models;
using Dapper;

namespace ClubManagement.Controllers
{
    public class SinhVienController : Controller
    {
        private readonly DbContext _dbContext;

        public SinhVienController(DbContext dbContext)
        {
            _dbContext = dbContext;
        }

        public async Task<IActionResult> Index()
        {
            using var connection = _dbContext.GetConnection();
            var sinhViens = await connection.QueryAsync<SinhVien>(@"
                SELECT sv.*, l.TenLop, l.Khoa 
                FROM vw_SinhVien_Global sv
                LEFT JOIN vw_Lop_Global l ON sv.MaLop = l.MaLop
                ORDER BY sv.MaSV");
            return View(sinhViens);
        }

        public async Task<IActionResult> Create()
        {
            using var connection = _dbContext.GetConnection();
            ViewBag.DanhSachLop = await connection.QueryAsync<Lop>("SELECT * FROM vw_Lop_Global ORDER BY MaLop");
            return View();
        }

        [HttpPost]
        public async Task<IActionResult> Create(SinhVien sinhVien)
        {
            if (!ModelState.IsValid)
            {
                using var conn = _dbContext.GetConnection();
                ViewBag.DanhSachLop = await conn.QueryAsync<Lop>("SELECT * FROM vw_Lop_Global ORDER BY MaLop");
                return View(sinhVien);
            }

            using var connection = _dbContext.GetConnection();
            
            // Kiểm tra tuổi sinh viên phải từ 17 tuổi trở lên
            var age = DateTime.Now.Year - sinhVien.NgaySinh.Year;
            if (sinhVien.NgaySinh.Date > DateTime.Now.AddYears(-age)) age--;
            
            if (age < 17)
            {
                ModelState.AddModelError("NgaySinh", "Sinh viên không được dưới 17 tuổi");
                ViewBag.DanhSachLop = await connection.QueryAsync<Lop>("SELECT * FROM vw_Lop_Global ORDER BY MaLop");
                return View(sinhVien);
            }
            
            // Kiểm tra trùng mã sinh viên
            var exists = await connection.QueryFirstOrDefaultAsync<int>(
                "SELECT COUNT(1) FROM vw_SinhVien_Global WHERE MaSV = @MaSV",
                new { sinhVien.MaSV });
            
            if (exists > 0)
            {
                ModelState.AddModelError("MaSV", "Mã sinh viên đã tồn tại");
                ViewBag.DanhSachLop = await connection.QueryAsync<Lop>("SELECT * FROM vw_Lop_Global ORDER BY MaLop");
                return View(sinhVien);
            }

            await connection.ExecuteAsync(@"
                INSERT INTO vw_SinhVien_Global (MaSV, HoTen, Phai, NgaySinh, MaLop, HocBong) 
                VALUES (@MaSV, @HoTen, @Phai, @NgaySinh, @MaLop, @HocBong)",
                sinhVien);
            
            return RedirectToAction(nameof(Index));
        }

        public async Task<IActionResult> Edit(string id)
        {
            using var connection = _dbContext.GetConnection();
            var sinhVien = await connection.QueryFirstOrDefaultAsync<SinhVien>(
                "SELECT * FROM vw_SinhVien_Global WHERE MaSV = @MaSV",
                new { MaSV = id });
            
            if (sinhVien == null)
                return NotFound();
            
            ViewBag.DanhSachLop = await connection.QueryAsync<Lop>("SELECT * FROM vw_Lop_Global ORDER BY MaLop");
            return View(sinhVien);
        }

        [HttpPost]
        public async Task<IActionResult> Edit(SinhVien sinhVien)
        {
            if (!ModelState.IsValid)
            {
                using var conn = _dbContext.GetConnection();
                ViewBag.DanhSachLop = await conn.QueryAsync<Lop>("SELECT * FROM vw_Lop_Global ORDER BY MaLop");
                return View(sinhVien);
            }

            using var connection = _dbContext.GetConnection();
            
            // Kiểm tra tuổi sinh viên phải từ 17 tuổi trở lên
            var age = DateTime.Now.Year - sinhVien.NgaySinh.Year;
            if (sinhVien.NgaySinh.Date > DateTime.Now.AddYears(-age)) age--;
            
            if (age < 17)
            {
                ModelState.AddModelError("NgaySinh", "Sinh viên không được dưới 17 tuổi");
                ViewBag.DanhSachLop = await connection.QueryAsync<Lop>("SELECT * FROM vw_Lop_Global ORDER BY MaLop");
                return View(sinhVien);
            }
            
            await connection.ExecuteAsync(@"
                UPDATE vw_SinhVien_Global 
                SET HoTen = @HoTen, Phai = @Phai, NgaySinh = @NgaySinh, MaLop = @MaLop, HocBong = @HocBong 
                WHERE MaSV = @MaSV",
                sinhVien);
            
            return RedirectToAction(nameof(Index));
        }

        public async Task<IActionResult> Delete(string id)
        {
            using var connection = _dbContext.GetConnection();
            var sinhVien = await connection.QueryFirstOrDefaultAsync<SinhVien>(@"
                SELECT sv.*, l.TenLop, l.Khoa 
                FROM vw_SinhVien_Global sv
                LEFT JOIN vw_Lop_Global l ON sv.MaLop = l.MaLop
                WHERE sv.MaSV = @MaSV",
                new { MaSV = id });
            
            if (sinhVien == null)
                return NotFound();
            
            return View(sinhVien);
        }

        [HttpPost, ActionName("Delete")]
        public async Task<IActionResult> DeleteConfirmed(string id)
        {
            using var connection = _dbContext.GetConnection();
            await connection.ExecuteAsync(
                "DELETE FROM vw_SinhVien_Global WHERE MaSV = @MaSV",
                new { MaSV = id });
            
            return RedirectToAction(nameof(Index));
        }
    }
}
