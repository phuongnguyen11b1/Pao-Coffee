using System;
using System.Collections.Generic;

namespace PaoCoffee.Api.DTOs
{
    public class OrderCreateDto
    {
        public int TableID { get; set; }
        public string CustomerName { get; set; }
        public string CustomerPhone { get; set; }
        public string Notes { get; set; }
        public string Status { get; set; }
        public string OrderType { get; set; }
        public DateTime CreatedAt { get; set; }
        public List<OrderDetailDto> OrderDetails { get; set; }
        public List<PaymentDto> Payments { get; set; }
    }

    public class OrderDetailDto
    {
        public int ProductID { get; set; }
        public int Quantity { get; set; }
        public decimal Price { get; set; }
        public string? ProductName { get; set; }
        public string? ProductImageUrl { get; set; }
        public string? Notes { get; set; }
    }

    public class PaymentDto
    {
        public decimal Amount { get; set; }
        public string? PaymentMethod { get; set; }
        public string? PaymentStatus { get; set; }
        public string? QRCode { get; set; }
        public string? BankAccount { get; set; }
        public string? BankName { get; set; }
    }
}
