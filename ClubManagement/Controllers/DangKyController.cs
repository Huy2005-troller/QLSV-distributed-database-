using Microsoft.AspNetCore.Mvc;
using ClubManagement.Data;
using ClubManagement.Models;
using Dapper;

namespace ClubManagement.Controllers
{
    public class DangKyController : Controller
    {
        private readonly DbContext _dbContext;

        public DangKyController(DbContext dbContext)
        {
            _dbContext = dbContext;
        }

        public async Task<IActionResult> Index()
        {
            using var connection = _dbContext.GetConnection();
            var dangKys = await connection.QueryAsync<DangKy>(@"
                SELECT dk.*, sv.HoTen as HoTenSV 
                FROM vw_DangKy_Global dk
                LEFT JOIN vw_SinhVien_Global sv ON dk.MaSV = sv.MaSV
                ORDER BY dk.MaSV, dk.MaMon");
            return View(dangKys);
        }

        public async Task<IActionResult> Create()
        {
            using var connection = _dbContext.GetConnection();
            ViewBag.DanhSachSinhVien = await connection.QueryAsync<SinhVien>("SELECT * FROM vw_SinhVien_Global ORDER BY MaSV");
            return View();
        }

        [HttpPost]
        public async Task<IActionResult> Create(DangKy dangKy)
        {
            if (!ModelState.IsValid)
            {
                using var conn = _dbContext.GetConnection();
                ViewBag.DanhSachSinhVien = await conn.QueryAsync<SinhVien>("SELECT * FROM vw_SinhVien_Global ORDER BY MaSV");
                return View(dangKy);
            }

            using var connection = _dbContext.GetConnection();
            
            // Kiểm tra xem đã tồn tại chưa
            var existing = await connection.QueryFirstOrDefaultAsync<DangKy>(
                "SELECT * FROM vw_DangKy_Global WHERE MaSV = @MaSV AND MaMon = @MaMon",
                new { dangKy.MaSV, dangKy.MaMon });
            
            if (existing != null)
            {
                // Nếu đã tồn tại, update điểm
                await connection.ExecuteAsync(@"
                    UPDATE vw_DangKy_Global 
                    SET Diem1 = @Diem1, Diem2 = @Diem2, Diem3 = @Diem3 
                    WHERE MaSV = @MaSV AND MaMon = @MaMon",
                    dangKy);
            }
            else
            {
                // Nếu chưa tồn tại, insert mới
                await connection.ExecuteAsync(@"
                    INSERT INTO vw_DangKy_Global (MaSV, MaMon, Diem1, Diem2, Diem3) 
                    VALUES (@MaSV, @MaMon, @Diem1, @Diem2, @Diem3)",
                    dangKy);
            }
            
            return RedirectToAction(nameof(Index));
        }

        public async Task<IActionResult> Edit(string maSV, string maMon)
        {
            using var connection = _dbContext.GetConnection();
            var dangKy = await connection.QueryFirstOrDefaultAsync<DangKy>(
                "SELECT * FROM vw_DangKy_Global WHERE MaSV = @MaSV AND MaMon = @MaMon",
                new { MaSV = maSV, MaMon = maMon });
            
            if (dangKy == null)
                return NotFound();
            
            ViewBag.DanhSachSinhVien = await connection.QueryAsync<SinhVien>("SELECT * FROM vw_SinhVien_Global ORDER BY MaSV");
            return View(dangKy);
        }

        [HttpPost]
        public async Task<IActionResult> Edit(DangKy dangKy)
        {
            if (!ModelState.IsValid)
            {
                using var conn = _dbContext.GetConnection();
                ViewBag.DanhSachSinhVien = await conn.QueryAsync<SinhVien>("SELECT * FROM vw_SinhVien_Global ORDER BY MaSV");
                return View(dangKy);
            }

            using var connection = _dbContext.GetConnection();
            await connection.ExecuteAsync(@"
                UPDATE vw_DangKy_Global 
                SET Diem1 = @Diem1, Diem2 = @Diem2, Diem3 = @Diem3 
                WHERE MaSV = @MaSV AND MaMon = @MaMon",
                dangKy);
            
            return RedirectToAction(nameof(Index));
        }

        public async Task<IActionResult> Delete(string maSV, string maMon)
        {
            using var connection = _dbContext.GetConnection();
            var dangKy = await connection.QueryFirstOrDefaultAsync<DangKy>(@"
                SELECT dk.*, sv.HoTen as HoTenSV 
                FROM vw_DangKy_Global dk
                LEFT JOIN vw_SinhVien_Global sv ON dk.MaSV = sv.MaSV
                WHERE dk.MaSV = @MaSV AND dk.MaMon = @MaMon",
                new { MaSV = maSV, MaMon = maMon });
            
            if (dangKy == null)
                return NotFound();
            
            return View(dangKy);
        }

        [HttpPost, ActionName("Delete")]
        public async Task<IActionResult> DeleteConfirmed(string maSV, string maMon)
        {
            using var connection = _dbContext.GetConnection();
            await connection.ExecuteAsync(
                "DELETE FROM vw_DangKy_Global WHERE MaSV = @MaSV AND MaMon = @MaMon",
                new { MaSV = maSV, MaMon = maMon });
            
            return RedirectToAction(nameof(Index));
        }

        [HttpGet]
        public async Task<IActionResult> CheckExisting(string maSV, string maMon)
        {
            if (string.IsNullOrEmpty(maSV) || string.IsNullOrEmpty(maMon))
                return Json(new { exists = false });

            using var connection = _dbContext.GetConnection();
            var existing = await connection.QueryFirstOrDefaultAsync<DangKy>(
                "SELECT * FROM vw_DangKy_Global WHERE MaSV = @MaSV AND MaMon = @MaMon",
                new { MaSV = maSV, MaMon = maMon });
            
            return Json(new { 
                exists = existing != null,
                diem1 = existing?.Diem1,
                diem2 = existing?.Diem2,
                diem3 = existing?.Diem3
            });
        }
    }
}
