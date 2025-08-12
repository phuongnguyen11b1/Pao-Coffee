using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using PaoCoffee.Api.Models;

namespace PaoCoffee.Api.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class StatisticController : ControllerBase
    {
        private readonly PaoCoffeeDbContext _context;
        public StatisticController(PaoCoffeeDbContext context)
        {
            _context = context;
        }
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Statistic>>> GetStatistics()
        {
            return await _context.Statistic.ToListAsync();
        }
        [HttpGet("{id}")]
        public async Task<ActionResult<Statistic>> GetStatistic(int id)
        {
            var stat = await _context.Statistic.FindAsync(id);
            if (stat == null) return NotFound();
            return stat;
        }
        [HttpPost]
        public async Task<ActionResult<Statistic>> PostStatistic(Statistic stat)
        {
            _context.Statistic.Add(stat);
            await _context.SaveChangesAsync();
            return CreatedAtAction(nameof(GetStatistic), new { id = stat.StatID }, stat);
        }
        [HttpPut("{id}")]
        public async Task<IActionResult> PutStatistic(int id, Statistic stat)
        {
            if (id != stat.StatID) return BadRequest();
            _context.Entry(stat).State = EntityState.Modified;
            try { await _context.SaveChangesAsync(); }
            catch (DbUpdateConcurrencyException)
            {
                if (!_context.Statistic.Any(e => e.StatID == id)) return NotFound();
                else throw;
            }
            return NoContent();
        }
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteStatistic(int id)
        {
            var stat = await _context.Statistic.FindAsync(id);
            if (stat == null) return NotFound();
            _context.Statistic.Remove(stat);
            await _context.SaveChangesAsync();
            return NoContent();
        }
        // Hàm tổng hợp thống kê cho 1 ngày (có thể gọi từ nơi khác hoặc endpoint riêng)
        [NonAction]
        public async Task UpdateDailyStatistic(DateTime date)
        {
            var completedOrders = await _context.Orders
                .Where(o => o.Status.ToLower() == "completed" && o.PaidAt.HasValue && o.PaidAt.Value.Date == date.Date)
                .Include(o => o.OrderDetails)
                .Include(o => o.Payments)
                .ToListAsync();

            int totalOrders = completedOrders.Count;
            decimal totalRevenue = 0, cashRevenue = 0, transferRevenue = 0;
            var productCount = new Dictionary<string, int>();

            foreach (var order in completedOrders)
            {
                // Lấy payment mới nhất (hoặc đầu tiên)
                var payment = order.Payments.OrderByDescending(p => p.CreatedAt).FirstOrDefault();
                if (payment != null)
                {
                    totalRevenue += payment.Amount;
                    if ((payment.PaymentMethod ?? "").ToLower() == "cash")
                        cashRevenue += payment.Amount;
                    else if ((payment.PaymentMethod ?? "").ToLower().Contains("bank"))
                        transferRevenue += payment.Amount;
                }
                // Đếm số lượng từng món
                foreach (var detail in order.OrderDetails)
                {
                    string key = detail.ProductName ?? detail.ProductID.ToString();
                    if (!productCount.ContainsKey(key))
                        productCount[key] = 0;
                    productCount[key] += detail.Quantity;
                }
            }
            // Lấy top 5 sản phẩm bán chạy
            var topProducts = productCount
                .OrderByDescending(x => x.Value)
                .Take(5)
                .Select(x => new { Name = x.Key, Quantity = x.Value })
                .ToList();
            var topProductsJson = System.Text.Json.JsonSerializer.Serialize(topProducts);

            // Lưu vào bảng Statistic
            var stat = await _context.Statistic.FirstOrDefaultAsync(s => s.Date.Date == date.Date);
            if (stat == null)
            {
                stat = new Statistic
                {
                    Date = date.Date,
                    TotalOrders = totalOrders,
                    TotalRevenue = totalRevenue,
                    CashRevenue = cashRevenue,
                    TransferRevenue = transferRevenue,
                    PopularProducts = topProductsJson,
                    CreatedAt = DateTime.Now
                };
                _context.Statistic.Add(stat);
            }
            else
            {
                stat.TotalOrders = totalOrders;
                stat.TotalRevenue = totalRevenue;
                stat.CashRevenue = cashRevenue;
                stat.TransferRevenue = transferRevenue;
                stat.PopularProducts = topProductsJson;
                stat.CreatedAt = DateTime.Now;
            }
            await _context.SaveChangesAsync();
        }
        [HttpGet("daily")]
        public async Task<IActionResult> GetDailyStatistic([FromQuery] DateTime date)
        {
            var stat = await _context.Statistic.FirstOrDefaultAsync(s => s.Date.Date == date.Date);
            if (stat == null) return NotFound();
            var topProducts = new List<object>();
            if (!string.IsNullOrEmpty(stat.PopularProducts))
            {
                try {
                    topProducts = System.Text.Json.JsonSerializer.Deserialize<List<object>>(stat.PopularProducts);
                } catch {}
            }
            return Ok(new {
                stat.Date,
                stat.TotalOrders,
                stat.TotalRevenue,
                stat.CashRevenue,
                stat.TransferRevenue,
                TopProducts = topProducts
            });
        }
        [HttpGet("weekly")]
        public async Task<IActionResult> GetWeeklyStatistic([FromQuery] DateTime startDate, [FromQuery] DateTime endDate)
        {
            // Lấy thống kê ngày trong khoảng tuần
            var stats = await _context.Statistic
                .Where(s => s.Date.Date >= startDate.Date && s.Date.Date <= endDate.Date)
                .ToListAsync();

            var totalRevenue = stats.Sum(s => s.TotalRevenue);
            var cashRevenue = stats.Sum(s => s.CashRevenue);
            var transferRevenue = stats.Sum(s => s.TransferRevenue);
            var totalOrders = stats.Sum(s => s.TotalOrders);

            // Lấy lại đơn hàng để thống kê số lượng đơn và top sản phẩm như cũ
            var completedOrders = await _context.Orders
                .Where(o => o.Status.ToLower() == "completed" 
                       && o.PaidAt.HasValue 
                       && o.PaidAt.Value.Date >= startDate.Date 
                       && o.PaidAt.Value.Date <= endDate.Date)
                .Include(o => o.OrderDetails)
                .Include(o => o.Payments)
                .ToListAsync();

            int dineInOrders = completedOrders.Count(o => o.OrderType.ToLower().Contains("tại quán"));
            int takeAwayOrders = completedOrders.Count(o => 
                o.OrderType.ToLower().Contains("mang về") || 
                o.OrderType.ToLower().Contains("take away"));

            var productQuantities = new Dictionary<string, (string Name, int Quantity, decimal Price, string ImageUrl)>();
            foreach (var order in completedOrders)
            {
                foreach (var detail in order.OrderDetails)
                {
                    var key = detail.ProductName ?? detail.ProductID.ToString();
                    if (!productQuantities.ContainsKey(key))
                    {
                        productQuantities[key] = (detail.ProductName ?? "", detail.Quantity, detail.Price, "");
                    }
                    else
                    {
                        var current = productQuantities[key];
                        productQuantities[key] = (current.Name, current.Quantity + detail.Quantity, current.Price, current.ImageUrl);
                    }
                }
            }
            var topProducts = productQuantities
                .OrderByDescending(x => x.Value.Quantity)
                .Take(5)
                .Select(x => new
                {
                    Name = x.Value.Name,
                    Quantity = x.Value.Quantity,
                    Price = x.Value.Price,
                    ImageUrl = x.Value.ImageUrl
                })
                .ToList();

            return Ok(new
            {
                StartDate = startDate,
                EndDate = endDate,
                TotalOrders = totalOrders,
                DineInOrders = dineInOrders,
                TakeAwayOrders = takeAwayOrders,
                TotalRevenue = totalRevenue,
                CashRevenue = cashRevenue,
                TransferRevenue = transferRevenue,
                TopProducts = topProducts
            });
        }

        [HttpGet("monthly")]
        public async Task<IActionResult> GetMonthlyStatistic([FromQuery] int year, [FromQuery] int month)
        {
            var startDate = new DateTime(year, month, 1);
            var endDate = startDate.AddMonths(1).AddDays(-1);
            // Lấy thống kê ngày trong khoảng tháng
            var stats = await _context.Statistic
                .Where(s => s.Date.Date >= startDate.Date && s.Date.Date <= endDate.Date)
                .ToListAsync();

            var totalRevenue = stats.Sum(s => s.TotalRevenue);
            var cashRevenue = stats.Sum(s => s.CashRevenue);
            var transferRevenue = stats.Sum(s => s.TransferRevenue);
            var totalOrders = stats.Sum(s => s.TotalOrders);

            // Lấy lại đơn hàng để thống kê số lượng đơn và top sản phẩm như cũ
            var completedOrders = await _context.Orders
                .Where(o => o.Status.ToLower() == "completed" 
                       && o.PaidAt.HasValue 
                       && o.PaidAt.Value.Date >= startDate.Date 
                       && o.PaidAt.Value.Date <= endDate.Date)
                .Include(o => o.OrderDetails)
                .Include(o => o.Payments)
                .ToListAsync();

            int dineInOrders = completedOrders.Count(o => o.OrderType.ToLower().Contains("tại quán"));
            int takeAwayOrders = completedOrders.Count(o => 
                o.OrderType.ToLower().Contains("mang về") || 
                o.OrderType.ToLower().Contains("take away"));

            var productQuantities = new Dictionary<string, (string Name, int Quantity, decimal Price, string ImageUrl)>();
            foreach (var order in completedOrders)
            {
                foreach (var detail in order.OrderDetails)
                {
                    var key = detail.ProductName ?? detail.ProductID.ToString();
                    if (!productQuantities.ContainsKey(key))
                    {
                        productQuantities[key] = (detail.ProductName ?? "", detail.Quantity, detail.Price, "");
                    }
                    else
                    {
                        var current = productQuantities[key];
                        productQuantities[key] = (current.Name, current.Quantity + detail.Quantity, current.Price, current.ImageUrl);
                    }
                }
            }
            var topProducts = productQuantities
                .OrderByDescending(x => x.Value.Quantity)
                .Take(5)
                .Select(x => new
                {
                    Name = x.Value.Name,
                    Quantity = x.Value.Quantity,
                    Price = x.Value.Price,
                    ImageUrl = x.Value.ImageUrl
                })
                .ToList();

            return Ok(new
            {
                StartDate = startDate,
                EndDate = endDate,
                TotalOrders = totalOrders,
                DineInOrders = dineInOrders,
                TakeAwayOrders = takeAwayOrders,
                TotalRevenue = totalRevenue,
                CashRevenue = cashRevenue,
                TransferRevenue = transferRevenue,
                TopProducts = topProducts
            });
        }
    }
}
