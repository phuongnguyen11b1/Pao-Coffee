using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PaoCoffee.Api.Models
{
    [Table("Statistic")]
    public class Statistic
    {
        [Key]
        public int StatID { get; set; }
        public DateTime Date { get; set; }
        public int TotalOrders { get; set; }
        [Column(TypeName = "decimal(18,2)")]
        public decimal TotalRevenue { get; set; }
        [Column(TypeName = "decimal(18,2)")]
        public decimal CashRevenue { get; set; }
        [Column(TypeName = "decimal(18,2)")]
        public decimal TransferRevenue { get; set; }
        public string? PopularProducts { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}