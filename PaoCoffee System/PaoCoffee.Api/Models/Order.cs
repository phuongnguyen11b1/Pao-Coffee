using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace PaoCoffee.Api.Models
{
    public class Order
    {
        public int OrderID { get; set; }
        public int TableID { get; set; }
        public Table Table { get; set; }
        public string CustomerName { get; set; }
        public string CustomerPhone { get; set; }
        public string Notes { get; set; }
        public string Status { get; set; } = "Pending";
        public string OrderType { get; set; } = "Tại quán";
        public DateTime CreatedAt { get; set; } = DateTime.Now;
        public DateTime? UpdatedAt { get; set; }
        public DateTime? ConfirmedAt { get; set; }
        public DateTime? PreparingAt { get; set; }
        public DateTime? ServedAt { get; set; }
        public DateTime? PaidAt { get; set; }
        public DateTime? CancelledAt { get; set; }
        public DateTime? CompletedAt { get; set; }
        public ICollection<OrderDetail> OrderDetails { get; set; }
        public ICollection<Payment> Payments { get; set; }
    }
}