using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using PaoCoffee.Api.Models;
using PaoCoffee.Api.DTOs;

namespace PaoCoffee.Api.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class PaymentController : ControllerBase
    {
        private readonly PaoCoffeeDbContext _context;
        public PaymentController(PaoCoffeeDbContext context)
        {
            _context = context;
        }
        [HttpGet]
        public async Task<ActionResult<IEnumerable<PaymentResponseDto>>> GetPayments()
        {
            var payments = await _context.Payments.ToListAsync();
            var result = payments.Select(p => new PaymentResponseDto
            {
                PaymentID = p.PaymentID,
                OrderID = p.OrderID,
                Amount = p.Amount,
                PaymentMethod = p.PaymentMethod,
                PaymentStatus = p.PaymentStatus,
                QRCode = p.QRCode,
                BankAccount = p.BankAccount,
                BankName = p.BankName,
                CreatedAt = p.CreatedAt
            }).ToList();
            return Ok(result);
        }
        [HttpGet("{id}")]
        public async Task<ActionResult<PaymentResponseDto>> GetPayment(int id)
        {
            var p = await _context.Payments.FirstOrDefaultAsync(p => p.PaymentID == id);
            if (p == null) return NotFound();
            var dto = new PaymentResponseDto
            {
                PaymentID = p.PaymentID,
                OrderID = p.OrderID,
                Amount = p.Amount,
                PaymentMethod = p.PaymentMethod,
                PaymentStatus = p.PaymentStatus,
                QRCode = p.QRCode,
                BankAccount = p.BankAccount,
                BankName = p.BankName,
                CreatedAt = p.CreatedAt
            };
            return Ok(dto);
        }
        [HttpGet("by-order")]
        public async Task<ActionResult<PaymentResponseDto>> GetPaymentByOrder(int orderId, string status = "PayPending")
        {
            var payment = await _context.Payments
                .FirstOrDefaultAsync(p => p.OrderID == orderId && p.PaymentStatus.ToLower() == status.ToLower());
            if (payment == null)
            {
                // Thử tìm với các status cũ
                payment = await _context.Payments
                    .FirstOrDefaultAsync(p => p.OrderID == orderId && (p.PaymentStatus.ToLower() == "pending"));
            }
            if (payment == null) return NotFound();
            return Ok(new PaymentResponseDto
            {
                PaymentID = payment.PaymentID,
                OrderID = payment.OrderID,
                Amount = payment.Amount,
                PaymentMethod = payment.PaymentMethod,
                PaymentStatus = payment.PaymentStatus,
                QRCode = payment.QRCode,
                BankAccount = payment.BankAccount,
                BankName = payment.BankName,
                CreatedAt = payment.CreatedAt
            });
        }
        [HttpPost]
        public async Task<IActionResult> PostPayment([FromBody] PaymentCreateDto dto)
        {
            var order = await _context.Orders.FindAsync(dto.OrderID);
            if (order == null)
                return BadRequest(new { Error = "OrderID không tồn tại" });

            // Kiểm tra đã có payment chờ chưa (PayPending, Pending, pending)
            var existing = await _context.Payments
                .FirstOrDefaultAsync(p => p.OrderID == dto.OrderID && (
                    p.PaymentStatus.ToLower() == "paypending" ||
                    p.PaymentStatus.ToLower() == "pending"
                ));
            if (existing != null)
            {
                // Có rồi thì update phương thức và status
                existing.PaymentMethod = dto.PaymentMethod;
                existing.Amount = dto.Amount;
                existing.QRCode = dto.QRCode;
                existing.BankAccount = dto.BankAccount;
                existing.BankName = dto.BankName;
                existing.PaymentStatus = string.IsNullOrEmpty(dto.PaymentStatus) ? "PayPending" : dto.PaymentStatus;
                await _context.SaveChangesAsync();
                return Ok(new PaymentResponseDto
                {
                    PaymentID = existing.PaymentID,
                    OrderID = existing.OrderID,
                    Amount = existing.Amount,
                    PaymentMethod = existing.PaymentMethod,
                    PaymentStatus = existing.PaymentStatus,
                    QRCode = existing.QRCode,
                    BankAccount = existing.BankAccount,
                    BankName = existing.BankName,
                    CreatedAt = existing.CreatedAt
                });
            }

            // Nếu chưa có thì tạo mới, luôn set status là PayPending hoặc theo client
            var payment = new Payment
            {
                OrderID = dto.OrderID,
                Amount = dto.Amount,
                PaymentMethod = dto.PaymentMethod,
                PaymentStatus = string.IsNullOrEmpty(dto.PaymentStatus) ? "PayPending" : dto.PaymentStatus,
                QRCode = dto.QRCode,
                BankAccount = dto.BankAccount,
                BankName = dto.BankName,
                CreatedAt = DateTime.Now
            };

            _context.Payments.Add(payment);
            await _context.SaveChangesAsync();

            return Ok(new PaymentResponseDto
            {
                PaymentID = payment.PaymentID,
                OrderID = payment.OrderID,
                Amount = payment.Amount,
                PaymentMethod = payment.PaymentMethod,
                PaymentStatus = payment.PaymentStatus,
                QRCode = payment.QRCode,
                BankAccount = payment.BankAccount,
                BankName = payment.BankName,
                CreatedAt = payment.CreatedAt
            });
        }
        [HttpPut("{id}")]
        public async Task<IActionResult> PutPayment(int id, Payment payment)
        {
            if (id != payment.PaymentID) return BadRequest();
            _context.Entry(payment).State = EntityState.Modified;
            try { await _context.SaveChangesAsync(); }
            catch (DbUpdateConcurrencyException)
            {
                if (!_context.Payments.Any(e => e.PaymentID == id)) return NotFound();
                else throw;
            }
            return NoContent();
        }
        [HttpPut("update-method/{orderId}")]
        public async Task<IActionResult> UpdatePaymentMethod(int orderId, [FromBody] PaymentCreateDto dto)
        {
            var payment = await _context.Payments
                .FirstOrDefaultAsync(p => p.OrderID == orderId && (
                    p.PaymentStatus.ToLower() == "paypending" ||
                    p.PaymentStatus.ToLower() == "pending"
                ));
            if (payment == null) return NotFound();

            payment.PaymentMethod = dto.PaymentMethod;
            payment.Amount = dto.Amount;
            payment.QRCode = dto.QRCode;
            payment.BankAccount = dto.BankAccount;
            payment.BankName = dto.BankName;
            payment.PaymentStatus = "PayPending";
            await _context.SaveChangesAsync();

            return Ok(new PaymentResponseDto
            {
                PaymentID = payment.PaymentID,
                OrderID = payment.OrderID,
                Amount = payment.Amount,
                PaymentMethod = payment.PaymentMethod,
                PaymentStatus = payment.PaymentStatus,
                QRCode = payment.QRCode,
                BankAccount = payment.BankAccount,
                BankName = payment.BankName,
                CreatedAt = payment.CreatedAt
            });
        }
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeletePayment(int id)
        {
            var payment = await _context.Payments.FindAsync(id);
            if (payment == null) return NotFound();
            _context.Payments.Remove(payment);
            await _context.SaveChangesAsync();
            return NoContent();
        }

        // Thêm endpoint cập nhật PaymentStatus
        [HttpPut("update-status/{orderId}")]
        public async Task<IActionResult> UpdatePaymentStatus(int orderId, [FromBody] string newStatus)
        {
            var payment = await _context.Payments.FirstOrDefaultAsync(p => p.OrderID == orderId && (p.PaymentStatus.ToLower() == "paypending" || p.PaymentStatus.ToLower() == "pending"));
            if (payment == null)
            {
                // Nếu không tìm thấy trạng thái chờ, thử lấy payment mới nhất của order
                payment = await _context.Payments.Where(p => p.OrderID == orderId).OrderByDescending(p => p.CreatedAt).FirstOrDefaultAsync();
                if (payment == null) return NotFound();
            }
            payment.PaymentStatus = newStatus;
            await _context.SaveChangesAsync();
            return Ok(new { payment.PaymentID, payment.OrderID, payment.PaymentStatus });
        }
    }
}
