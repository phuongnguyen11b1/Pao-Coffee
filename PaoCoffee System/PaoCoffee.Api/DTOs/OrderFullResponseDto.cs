using System;
using System.Collections.Generic;

namespace PaoCoffee.Api.DTOs
{
    public class OrderFullResponseDto
    {
        public int OrderID { get; set; }
        public int TableID { get; set; }
        public string? CustomerName { get; set; }
        public string? CustomerPhone { get; set; }
        public string? Notes { get; set; }
        public string? Status { get; set; }
        public string? OrderType { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? ConfirmedAt { get; set; }
        public DateTime? PreparingAt { get; set; }
        public DateTime? ServedAt { get; set; }
        public DateTime? PaidAt { get; set; }
        public DateTime? CancelledAt { get; set; }
        public DateTime? CompletedAt { get; set; }
        public List<OrderDetailResponseDto>? OrderDetails { get; set; }
        public List<PaymentDto>? Payments { get; set; }
    }
}
