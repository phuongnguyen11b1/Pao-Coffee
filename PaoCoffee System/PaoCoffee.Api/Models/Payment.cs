using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PaoCoffee.Api.Models
{
    public class Payment
    {
        [Key]
        public int PaymentID { get; set; }
        public int OrderID { get; set; }
        [Column(TypeName = "decimal(18,2)")]
        public decimal Amount { get; set; }
        public required string PaymentMethod { get; set; }
        public required string PaymentStatus { get; set; } = "PayPending"; 
        public string? QRCode { get; set; }
        public string? BankAccount { get; set; }
        public string? BankName { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.Now;
        public Order Order { get; set; } = null!;
    }
}