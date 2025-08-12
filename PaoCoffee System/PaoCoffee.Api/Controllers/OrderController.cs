using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using PaoCoffee.Api.Models;
using PaoCoffee.Api.DTOs;

namespace PaoCoffee.Api.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class OrderController : ControllerBase
    {
        private readonly PaoCoffeeDbContext _context;
        public OrderController(PaoCoffeeDbContext context)
        {
            _context = context;
        }
        [HttpGet]
        public async Task<ActionResult<IEnumerable<OrderFullResponseDto>>> GetOrders()
        {
            var orders = await _context.Orders.Include(o => o.OrderDetails).Include(o => o.Payments).ToListAsync();
            var result = orders.Select(order => new OrderFullResponseDto {
                OrderID = order.OrderID,
                TableID = order.TableID,
                CustomerName = order.CustomerName,
                CustomerPhone = order.CustomerPhone,
                Notes = order.Notes,
                Status = order.Status,
                OrderType = order.OrderType,
                CreatedAt = order.CreatedAt,
                OrderDetails = order.OrderDetails?.Select(od => new OrderDetailResponseDto {
                    DetailID = od.DetailID,
                    OrderID = od.OrderID,
                    ProductID = od.ProductID,
                    Quantity = od.Quantity,
                    Price = od.Price,
                    Notes = od.Notes,
                    ProductName = od.ProductName,
                    ProductImageUrl = od.ProductImageUrl
                }).ToList(),
                Payments = order.Payments?.Select(p => new PaymentDto {
                    Amount = p.Amount,
                    PaymentMethod = p.PaymentMethod,
                    PaymentStatus = p.PaymentStatus,
                    QRCode = p.QRCode,
                    BankAccount = p.BankAccount,
                    BankName = p.BankName
                }).ToList()
            }).ToList();
            return Ok(result);
        }
        [HttpGet("{id}")]
        public async Task<ActionResult<OrderFullResponseDto>> GetOrder(int id)
        {
            var order = await _context.Orders.Include(o => o.OrderDetails).Include(o => o.Payments).FirstOrDefaultAsync(o => o.OrderID == id);
            if (order == null) return NotFound();
            var dto = new OrderFullResponseDto {
                OrderID = order.OrderID,
                TableID = order.TableID,
                CustomerName = order.CustomerName,
                CustomerPhone = order.CustomerPhone,
                Notes = order.Notes,
                Status = order.Status,
                OrderType = order.OrderType,
                CreatedAt = order.CreatedAt,
                OrderDetails = order.OrderDetails?.Select(od => new OrderDetailResponseDto {
                    DetailID = od.DetailID,
                    OrderID = od.OrderID,
                    ProductID = od.ProductID,
                    Quantity = od.Quantity,
                    Price = od.Price,
                    Notes = od.Notes,
                    ProductName = od.ProductName,
                    ProductImageUrl = od.ProductImageUrl
                }).ToList(),
                Payments = order.Payments?.Select(p => new PaymentDto {
                    Amount = p.Amount,
                    PaymentMethod = p.PaymentMethod,
                    PaymentStatus = p.PaymentStatus,
                    QRCode = p.QRCode,
                    BankAccount = p.BankAccount,
                    BankName = p.BankName
                }).ToList()
            };
            return Ok(dto);
        }
        [HttpPost]
        public async Task<ActionResult<Order>> PostOrder([FromBody] OrderCreateDto dto)
        {
            // Truy vấn Table từ database
            var table = await _context.Tables.FindAsync(dto.TableID);
            if (table == null)
                return BadRequest(new { Error = "TableID không tồn tại" });

            // Lấy thời gian Việt Nam
            var vnTimeZone = TimeZoneInfo.FindSystemTimeZoneById("SE Asia Standard Time");
            var nowVN = TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, vnTimeZone);

            // Map DTO sang entity Order
            var order = new Order
            {
                TableID = dto.TableID,
                Table = table,
                CustomerName = dto.CustomerName,
                CustomerPhone = dto.CustomerPhone,
                Notes = dto.Notes,
                Status = dto.Status,
                OrderType = dto.OrderType,
                CreatedAt = nowVN,
                OrderDetails = dto.OrderDetails?.Select(od => {
                    var product = string.IsNullOrEmpty(od.ProductName) || string.IsNullOrEmpty(od.ProductImageUrl)
                        ? _context.Products.FirstOrDefault(p => p.ProductID == od.ProductID)
                        : null;
                    return new OrderDetail {
                        ProductID = od.ProductID,
                        Quantity = od.Quantity,
                        Price = od.Price,
                        ProductName = !string.IsNullOrEmpty(od.ProductName) ? od.ProductName : product?.Name,
                        ProductImageUrl = !string.IsNullOrEmpty(od.ProductImageUrl) ? od.ProductImageUrl : (!string.IsNullOrEmpty(product?.ImageURL) ? $"/api/ImageProxy?url={Uri.EscapeDataString(product.ImageURL)}" : null),
                        Notes = od.Notes ?? ""
                    };
                }).ToList(),
                Payments = dto.Payments?.ConvertAll(p => new Payment {
                    Amount = p.Amount,
                    PaymentMethod = p.PaymentMethod ?? "Tiền mặt",
                    PaymentStatus = p.PaymentStatus ?? "Pending",
                    QRCode = p.QRCode,
                    BankAccount = p.BankAccount,
                    BankName = p.BankName
                })
            };

            _context.Orders.Add(order);
            await _context.SaveChangesAsync();
            //tránh vòng lặp tuần hoàn
            return Ok(new OrderResponseDto {
    OrderID = order.OrderID,
    TableID = order.TableID,
    CustomerName = order.CustomerName,
    CustomerPhone = order.CustomerPhone,
    Notes = order.Notes,
    Status = order.Status,
    OrderType = order.OrderType,
    CreatedAt = order.CreatedAt
});
        }
        [HttpPut("{id}")]
        public async Task<IActionResult> PutOrder(int id, Order order)
        {
            if (id != order.OrderID) return BadRequest();
            _context.Entry(order).State = EntityState.Modified;
            try { await _context.SaveChangesAsync(); }
            catch (DbUpdateConcurrencyException)
            {
                if (!_context.Orders.Any(e => e.OrderID == id)) return NotFound();
                else throw;
            }
            return NoContent();
        }
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteOrder(int id)
        {
            var order = await _context.Orders.FindAsync(id);
            if (order == null) return NotFound();
            _context.Orders.Remove(order);
            await _context.SaveChangesAsync();
            return NoContent();
        }
        [HttpPost("update-status")]
        public async Task<IActionResult> UpdateOrderStatus([FromBody] UpdateOrderStatusDto dto)
        {
            var order = await _context.Orders.FindAsync(dto.OrderID);
            if (order == null)
                return NotFound();
            
            order.Status = dto.Status;
            var now = DateTime.Now;
            
            if (!string.IsNullOrEmpty(dto.TimeField))
            {
                switch (dto.TimeField.ToLower())
                {
                    case "confirmedat":
                        if (order.ConfirmedAt == null)
                        {
                            order.ConfirmedAt = now;
                            _context.Entry(order).Property(o => o.ConfirmedAt).IsModified = true;
                        }
                        break;
                    case "processedat":
                        if (order.PreparingAt == null)
                        {
                            order.PreparingAt = now;
                            _context.Entry(order).Property(o => o.PreparingAt).IsModified = true;
                        }
                        break;
                    case "servedat":
                        if (order.ServedAt == null)
                        {
                            order.ServedAt = now;
                            _context.Entry(order).Property(o => o.ServedAt).IsModified = true;
                        }
                        break;
                    case "paidat":
                        if (order.PaidAt == null)
                        {
                            order.PaidAt = now;
                            _context.Entry(order).Property(o => o.PaidAt).IsModified = true;
                        }
                        break;
                    case "cancelledat":
                        if (order.CancelledAt == null)
                        {
                            order.CancelledAt = now;
                            _context.Entry(order).Property(o => o.CancelledAt).IsModified = true;
                        }
                        break;
                    case "completedat":
                        if (order.CompletedAt == null)
                        {
                            order.CompletedAt = now;
                            _context.Entry(order).Property(o => o.CompletedAt).IsModified = true;
                        }
                        break;
                }
            }

            try
            {
                _context.Entry(order).State = EntityState.Modified;
                await _context.SaveChangesAsync();

                // Nếu trạng thái mới là completed thì cập nhật thống kê
                if ((dto.Status ?? "").ToLower() == "completed")
                {
                    // Gọi trực tiếp hàm tổng hợp thống kê thay vì khởi tạo controller mới
                    await new StatisticController(_context).UpdateDailyStatistic(now.Date);
                }

                return Ok();
            }
            catch (Exception ex)
            {
                Console.WriteLine($"[ERROR] Lỗi khi cập nhật trạng thái đơn hàng {order.OrderID}: {ex.Message}");
                return StatusCode(500, $"Lỗi máy chủ nội bộ: {ex.Message}");
            }
        }
        // GET: api/Order/pending
        [HttpGet("pending")]
        public async Task<ActionResult<IEnumerable<OrderFullResponseDto>>> GetPendingOrders()
        {
            var orders = await _context.Orders
                .Include(o => o.OrderDetails)
                .Include(o => o.Payments)
                .Where(o => o.PaidAt == null)
                .OrderByDescending(o => o.CreatedAt)
                .ToListAsync();

            var result = orders.Select(order => new OrderFullResponseDto {
                OrderID = order.OrderID,
                TableID = order.TableID,
                CustomerName = order.CustomerName,
                CustomerPhone = order.CustomerPhone,
                Notes = order.Notes,
                Status = order.Status,
                OrderType = order.OrderType,
                CreatedAt = order.CreatedAt,
                PaidAt = order.PaidAt,
                OrderDetails = order.OrderDetails?.Select(od => new OrderDetailResponseDto {
                    DetailID = od.DetailID,
                    OrderID = od.OrderID,
                    ProductID = od.ProductID,
                    Quantity = od.Quantity,
                    Price = od.Price,
                    Notes = od.Notes,
                    ProductName = od.ProductName,
                    ProductImageUrl = od.ProductImageUrl
                }).ToList(),
                Payments = order.Payments?.Select(p => new PaymentDto {
                    Amount = p.Amount,
                    PaymentMethod = p.PaymentMethod,
                    PaymentStatus = p.PaymentStatus,
                    QRCode = p.QRCode,
                    BankAccount = p.BankAccount,
                    BankName = p.BankName
                }).ToList()
            }).ToList();
            return Ok(result);
        }

        // GET: api/Order/completed
        [HttpGet("completed")]
        public async Task<ActionResult<IEnumerable<OrderFullResponseDto>>> GetCompletedOrders()
        {
            var completedStatuses = new[] { "completed", "complete", "hoàn thành" };
            var orders = await _context.Orders
                .Include(o => o.OrderDetails)
                .Include(o => o.Payments)
                .Where(o => (o.PaidAt != null) || (completedStatuses.Contains(o.Status.ToLower())))
                .OrderByDescending(o => o.PaidAt ?? o.CompletedAt ?? o.CreatedAt)
                .ToListAsync();

            var result = orders.Select(order => new OrderFullResponseDto {
                OrderID = order.OrderID,
                TableID = order.TableID,
                CustomerName = order.CustomerName,
                CustomerPhone = order.CustomerPhone,
                Notes = order.Notes,
                Status = order.Status,
                OrderType = order.OrderType,
                CreatedAt = order.CreatedAt,
                PaidAt = order.PaidAt,
                CompletedAt = order.CompletedAt,
                OrderDetails = order.OrderDetails?.Select(od => new OrderDetailResponseDto {
                    DetailID = od.DetailID,
                    OrderID = od.OrderID,
                    ProductID = od.ProductID,
                    Quantity = od.Quantity,
                    Price = od.Price,
                    Notes = od.Notes,
                    ProductName = od.ProductName,
                    ProductImageUrl = od.ProductImageUrl
                }).ToList(),
                Payments = order.Payments?.Select(p => new PaymentDto {
                    Amount = p.Amount,
                    PaymentMethod = p.PaymentMethod,
                    PaymentStatus = p.PaymentStatus,
                    QRCode = p.QRCode,
                    BankAccount = p.BankAccount,
                    BankName = p.BankName
                }).ToList()
            }).ToList();
            return Ok(result);
        }
    }
}

