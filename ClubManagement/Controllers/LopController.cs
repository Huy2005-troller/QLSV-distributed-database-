using Microsoft.AspNetCore.Mvc;
using ClubManagement.Data;
using ClubManagement.Models;
using Dapper;

namespace ClubManagement.Controllers
{
    public class LopController : Controller
    {
        private readonly DbContext _dbContext;

        public LopController(DbContext dbContext)
        {
            _dbContext = dbContext;
        }

        public async Task<IActionResult> Index()
        {
            using var connection = _dbContext.GetConnection();
            var lops = await connection.QueryAsync<Lop>("SELECT * FROM vw_Lop_Global ORDER BY MaLop");
            return View(lops);
        }

        public IActionResult Create()
        {
            return View();
        }

        [HttpPost]
        public async Task<IActionResult> Create(Lop lop)
        {
            if (!ModelState.IsValid)
                return View(lop);

            using var connection = _dbContext.GetConnection();
            
            // Kiểm tra trùng mã lớp
            var exists = await connection.QueryFirstOrDefaultAsync<int>(
                "SELECT COUNT(1) FROM vw_Lop_Global WHERE MaLop = @MaLop",
                new { lop.MaLop });
            
            if (exists > 0)
            {
                ModelState.AddModelError("MaLop", "Mã lớp đã tồn tại");
                return View(lop);
            }

            await connection.ExecuteAsync(
                "INSERT INTO vw_Lop_Global (MaLop, TenLop, Khoa) VALUES (@MaLop, @TenLop, @Khoa)",
                lop);
            
            return RedirectToAction(nameof(Index));
        }

        public async Task<IActionResult> Edit(string id)
        {
            using var connection = _dbContext.GetConnection();
            var lop = await connection.QueryFirstOrDefaultAsync<Lop>(
                "SELECT * FROM vw_Lop_Global WHERE MaLop = @MaLop",
                new { MaLop = id });
            
            if (lop == null)
                return NotFound();
            
            return View(lop);
        }

        [HttpPost]
        public async Task<IActionResult> Edit(Lop lop)
        {
            if (!ModelState.IsValid)
                return View(lop);

            using var connection = _dbContext.GetConnection();
            await connection.ExecuteAsync(
                "UPDATE vw_Lop_Global SET TenLop = @TenLop, Khoa = @Khoa WHERE MaLop = @MaLop",
                lop);
            
            return RedirectToAction(nameof(Index));
        }

        public async Task<IActionResult> Delete(string id)
        {
            using var connection = _dbContext.GetConnection();
            var lop = await connection.QueryFirstOrDefaultAsync<Lop>(
                "SELECT * FROM vw_Lop_Global WHERE MaLop = @MaLop",
                new { MaLop = id });
            
            if (lop == null)
                return NotFound();
            
            return View(lop);
        }

        [HttpPost, ActionName("Delete")]
        public async Task<IActionResult> DeleteConfirmed(string id)
        {
            using var connection = _dbContext.GetConnection();
            await connection.ExecuteAsync(
                "DELETE FROM vw_Lop_Global WHERE MaLop = @MaLop",
                new { MaLop = id });
            
            return RedirectToAction(nameof(Index));
        }
    }
}
