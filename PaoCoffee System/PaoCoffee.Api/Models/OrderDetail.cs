using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PaoCoffee.Api.Models
{
    public class OrderDetail
    {
        // ... các trường cũ
        // Snapshot product info for fast display
        public string? ProductName { get; set; }
        public string? ProductImageUrl { get; set; }
        [Key]
        public int DetailID { get; set; }
        public int OrderID { get; set; }
        [ForeignKey("OrderID")]
        public Order Order { get; set; }
        public int ProductID { get; set; }
        [ForeignKey("ProductID")]
        public Product Product { get; set; }
        public int Quantity { get; set; }
        [Column(TypeName = "decimal(18,2)")]
        public decimal Price { get; set; }
        public string Notes { get; set; }
        
    }
}