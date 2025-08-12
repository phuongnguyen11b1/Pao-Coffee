using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using PaoCoffee.Api.Dtos;
using PaoCoffee.Api.Models;

namespace PaoCoffee.Api.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class CategoryController : ControllerBase
    {
        private readonly PaoCoffeeDbContext _context;
        public CategoryController(PaoCoffeeDbContext context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<ActionResult<IEnumerable<CategoryDto>>> GetCategories()
        {
            var categories = await _context.Categories
                .Include(c => c.Products)
                .Select(c => new CategoryDto
                {
                    CategoryID = c.CategoryID,
                    Name = c.Name,
                    Products = c.Products.Select(p => new ProductDto
                    {
                        ProductID = p.ProductID,
                        Name = p.Name,
                        Price = (double)p.Price,
                        ImageURL = p.ImageURL,
                        BestSeller = p.BestSeller
                    }).ToList()
                }).ToListAsync();
            return Ok(categories);
        }

        [HttpGet("{id}")]
        public async Task<ActionResult<CategoryDto>> GetCategory(int id)
        {
            var category = await _context.Categories
                .Include(c => c.Products)
                .Where(c => c.CategoryID == id)
                .Select(c => new CategoryDto
                {
                    CategoryID = c.CategoryID,
                    Name = c.Name,
                    Products = c.Products.Select(p => new ProductDto
                    {
                        ProductID = p.ProductID,
                        Name = p.Name,
                        Price = (double)p.Price,
                        ImageURL = p.ImageURL,
                        BestSeller = p.BestSeller
                    }).ToList()
                }).FirstOrDefaultAsync();
            if (category == null) return NotFound();
            return Ok(category);
        }

        [HttpPost]
        public async Task<ActionResult<CategoryDto>> PostCategory([FromBody] CategoryDto dto)
        {
            var category = new Category
            {
                Name = dto.Name
            };
            _context.Categories.Add(category);
            await _context.SaveChangesAsync();
            var result = new CategoryDto
            {
                CategoryID = category.CategoryID,
                Name = category.Name,
                Products = new List<ProductDto>()
            };
            return CreatedAtAction(nameof(GetCategory), new { id = category.CategoryID }, result);
        }

        [HttpPut("{id}")]
        public async Task<ActionResult<CategoryDto>> UpdateCategory(int id, [FromBody] CategoryDto dto)
        {
            var category = await _context.Categories.FindAsync(id);
            if (category == null)
                return NotFound();
            category.Name = dto.Name;
            await _context.SaveChangesAsync();
            var result = new CategoryDto
            {
                CategoryID = category.CategoryID,
                Name = category.Name,
                Products = await _context.Products
                    .Where(p => p.CategoryID == id)
                    .Select(p => new ProductDto
                    {
                        ProductID = p.ProductID,
                        Name = p.Name,
                        Price = (double)p.Price,
                        ImageURL = p.ImageURL,
                        BestSeller = p.BestSeller
                    }).ToListAsync()
            };
            return Ok(result);
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteCategory(int id)
        {
            var category = await _context.Categories.FindAsync(id);
            if (category == null) return NotFound();
            _context.Categories.Remove(category);
            await _context.SaveChangesAsync();
            return NoContent();
        }
    }
}
