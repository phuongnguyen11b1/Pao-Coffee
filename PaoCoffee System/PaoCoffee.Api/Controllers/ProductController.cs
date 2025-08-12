using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using PaoCoffee.Api.Models;
using PaoCoffee.Api.Dtos;

namespace PaoCoffee.Api.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ProductController : ControllerBase
    {
        private readonly PaoCoffeeDbContext _context;

        public ProductController(PaoCoffeeDbContext context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<ActionResult<IEnumerable<PaoCoffee.Api.Dtos.ProductDto>>> GetProducts()
        {
            var products = await _context.Products
                .Include(p => p.Category)
                .Select(p => new PaoCoffee.Api.Dtos.ProductDto
                {
                    ProductID = p.ProductID,
                    Name = p.Name,
                    Price = (double)p.Price,
                    ImageURL = p.ImageURL == null ? null : p.ImageURL,
                    BestSeller = p.BestSeller
                })
                .ToListAsync();
            return Ok(products);
        }

        [HttpGet("{id}")]
        public async Task<ActionResult<PaoCoffee.Api.Dtos.ProductDto>> GetProduct(int id)
        {
            var product = await _context.Products.Include(p => p.Category)
                .Where(p => p.ProductID == id)
                .Select(p => new PaoCoffee.Api.Dtos.ProductDto
                {
                    ProductID = p.ProductID,
                    Name = p.Name,
                    Price = (double)p.Price,
                    ImageURL = p.ImageURL == null ? null : p.ImageURL,
                    BestSeller = p.BestSeller
                }).FirstOrDefaultAsync();
            if (product == null) return NotFound();
            return Ok(product);
        }

        [HttpPost]
        public async Task<ActionResult<PaoCoffee.Api.Dtos.ProductDto>> PostProduct([FromBody] PaoCoffee.Api.Dtos.ProductCreateDto dto)
        {
            if (!ModelState.IsValid)
            {
                // Log lỗi ra console và trả về cho client
                var errors = ModelState.Values
                    .SelectMany(v => v.Errors)
                    .Select(e => e.ErrorMessage);
                Console.WriteLine("Validation errors: " + string.Join(", ", errors));
                return BadRequest(new { Errors = errors });
            }

            var product = new Product
            {
                Name = dto.Name,
                Price = dto.Price,
                CategoryID = dto.CategoryID,
                ImageURL = dto.ImageURL,
                BestSeller = dto.BestSeller,
                // Các thuộc tính khác sẽ dùng giá trị mặc định từ model Product
                CreatedAt = DateTime.Now,
                OrderDetails = new List<OrderDetail>()
            };

            _context.Products.Add(product);
            await _context.SaveChangesAsync();
            // Lấy lại product mới tạo, trả về dạng ProductDto
            var created = await _context.Products.Include(p => p.Category)
                .Where(p => p.ProductID == product.ProductID)
                .Select(p => new PaoCoffee.Api.Dtos.ProductDto
                {
                    ProductID = p.ProductID,
                    Name = p.Name,
                    Price = (double)p.Price,
                    ImageURL = p.ImageURL == null ? null : p.ImageURL,
                    BestSeller = p.BestSeller
                }).FirstOrDefaultAsync();
            return CreatedAtAction(nameof(GetProduct), new { id = product.ProductID }, created);
        }

        [HttpPut("{id}")]
        public async Task<IActionResult> PutProduct(int id, Product product)
        {
            if (id != product.ProductID) return BadRequest();
            _context.Entry(product).State = EntityState.Modified;
            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!_context.Products.Any(e => e.ProductID == id)) return NotFound();
                else throw;
            }
            return NoContent();
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteProduct(int id)
        {
            var product = await _context.Products.FindAsync(id);
            if (product == null) return NotFound();
            _context.Products.Remove(product);
            await _context.SaveChangesAsync();
            return NoContent();
        }
    }
}