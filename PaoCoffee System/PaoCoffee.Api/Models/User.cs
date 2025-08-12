using System.ComponentModel.DataAnnotations;

namespace PaoCoffee.Api.Models
{
    public class User
    {
        [Key]
        public int UserID { get; set; }
        [Required, MaxLength(20)]
        public string Phone { get; set; }
        [Required, MaxLength(100)]
        public string Password { get; set; }
        [Required, MaxLength(100)]
        public string FullName { get; set; }
        [Required, MaxLength(20)]
        public string Role { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.Now;
        public bool IsActive { get; set; } = true;
        public DateTime? BirthDate { get; set; }
        public string? Gender { get; set; }
    }
}