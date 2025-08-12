using System.ComponentModel.DataAnnotations;
using System.Collections.Generic;

namespace PaoCoffee.Api.Models
{
    public class Category
    {
        [Key]
        public int CategoryID { get; set; }
        [Required, MaxLength(100)]
        public string Name { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.Now;
        public ICollection<Product> Products { get; set; } = new List<Product>();
    }
}