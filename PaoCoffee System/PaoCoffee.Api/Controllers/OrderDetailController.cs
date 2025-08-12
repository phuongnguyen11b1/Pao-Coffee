using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using PaoCoffee.Api.Models;
using PaoCoffee.Api.DTOs;

namespace PaoCoffee.Api.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class OrderDetailController : ControllerBase
    {
        private readonly PaoCoffeeDbContext _context;
        public OrderDetailController(PaoCoffeeDbContext context)
        {
            _context = context;
        }
        [HttpGet]
        public async Task<ActionResult<IEnumerable<OrderDetailResponseDto>>> GetOrderDetails()
        {
            var details = await _context.OrderDetails.Include(od => od.Product).ToListAsync();
            var result = details.Select(od => new OrderDetailResponseDto {
                DetailID = od.DetailID,
                OrderID = od.OrderID,
                ProductID = od.ProductID,
                Quantity = od.Quantity,
                Price = od.Price,
                Notes = od.Notes,
                ProductName = od.Product != null ? od.Product.Name : null
            }).ToList();
            return Ok(result);
        }
        [HttpGet("{id}")]
        public async Task<ActionResult<OrderDetailResponseDto>> GetOrderDetail(int id)
        {
            var od = await _context.OrderDetails.Include(d => d.Product).FirstOrDefaultAsync(d => d.DetailID == id);
            if (od == null) return NotFound();
            var dto = new OrderDetailResponseDto {
                DetailID = od.DetailID,
                OrderID = od.OrderID,
                ProductID = od.ProductID,
                Quantity = od.Quantity,
                Price = od.Price,
                Notes = od.Notes,
                ProductName = od.Product != null ? od.Product.Name : null
            };
            return Ok(dto);
        }
        [HttpPost]
        public async Task<ActionResult<OrderDetail>> PostOrderDetail(OrderDetail detail)
        {
            // Lấy giá đúng từ bảng Product
            var product = await _context.Products.FindAsync(detail.ProductID);
            if (product == null)
            {
                return BadRequest("Product not found");
            }
            detail.Price = product.Price; // Lưu giá đúng, không sửa các trường khác

            _context.OrderDetails.Add(detail);
            await _context.SaveChangesAsync();
            return CreatedAtAction(nameof(GetOrderDetail), new { id = detail.DetailID }, detail);
        }
        [HttpPut("{id}")]
        public async Task<IActionResult> PutOrderDetail(int id, OrderDetail detail)
        {
            if (id != detail.DetailID) return BadRequest();
            _context.Entry(detail).State = EntityState.Modified;
            try { await _context.SaveChangesAsync(); }
            catch (DbUpdateConcurrencyException)
            {
                if (!_context.OrderDetails.Any(e => e.DetailID == id)) return NotFound();
                else throw;
            }
            return NoContent();
        }
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteOrderDetail(int id)
        {
            var detail = await _context.OrderDetails.FindAsync(id);
            if (detail == null) return NotFound();
            _context.OrderDetails.Remove(detail);
            await _context.SaveChangesAsync();
            return NoContent();
        }
    }
}
