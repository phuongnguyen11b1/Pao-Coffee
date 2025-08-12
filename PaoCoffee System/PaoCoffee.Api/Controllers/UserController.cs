using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using PaoCoffee.Api.Models;
using PaoCoffee.Api.Dtos;

namespace PaoCoffee.Api.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class UserController : ControllerBase
    {
        private readonly PaoCoffeeDbContext _context;
        public UserController(PaoCoffeeDbContext context)
        {
            _context = context;
        }
        [HttpGet]
        public async Task<ActionResult<IEnumerable<User>>> GetUsers()
        {
            return await _context.Users.ToListAsync();
        }
        [HttpGet("{id}")]
        public async Task<ActionResult<User>> GetUser(int id)
        {
            var user = await _context.Users.FindAsync(id);
            if (user == null) return NotFound();
            return user;
        }
        [HttpPost]
        public async Task<IActionResult> CreateUser([FromBody] User user)
        {
            if (await _context.Users.AnyAsync(u => u.Phone == user.Phone))
                return BadRequest("Số điện thoại đã tồn tại");
            _context.Users.Add(new User {
                Phone = user.Phone,
                Password = user.Password,
                FullName = user.FullName,
                Role = user.Role,
                BirthDate = user.BirthDate,
                Gender = user.Gender,
            });
            await _context.SaveChangesAsync();
            return StatusCode(201);
        }
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateUser(int id, [FromBody] User user)
        {
            var dbUser = await _context.Users.FindAsync(id);
            if (dbUser == null) return NotFound();
            dbUser.FullName = user.FullName;
            dbUser.Phone = user.Phone;
            dbUser.BirthDate = user.BirthDate;
            dbUser.Gender = user.Gender;
            await _context.SaveChangesAsync();
            return Ok();
        }
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteUser(int id)
        {
            var user = await _context.Users.FindAsync(id);
            if (user == null) return NotFound();
            _context.Users.Remove(user);
            await _context.SaveChangesAsync();
            return NoContent();
        }
        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginDto dto)
        {
            var user = await _context.Users.FirstOrDefaultAsync(u => u.Phone == dto.Phone && u.Password == dto.Password);
            if (user == null) return Unauthorized("Sai tài khoản hoặc mật khẩu");
            return Ok(user);
        }
        [HttpPost("change-password")]
        public async Task<IActionResult> ChangePassword([FromBody] ChangePasswordDto dto)
        {
            var user = await _context.Users.FindAsync(dto.UserID);
            if (user == null) return NotFound();
            if (user.Password != dto.OldPassword) return BadRequest("Mật khẩu cũ không đúng");
            user.Password = dto.NewPassword;
            await _context.SaveChangesAsync();
            return Ok();
        }
        [HttpPut("{id}/active")]
        public async Task<IActionResult> UpdateActiveStatus(int id, [FromBody] bool isActive)
        {
            var user = await _context.Users.FindAsync(id);
            if (user == null) return NotFound();
            user.IsActive = isActive;
            await _context.SaveChangesAsync();
            return Ok();
        }
    }
}
