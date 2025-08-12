using System;

namespace PaoCoffee.Api.DTOs
{
    public class OrderDetailResponseDto
    {
        public int DetailID { get; set; }
        public int OrderID { get; set; }
        public int ProductID { get; set; }
        public int Quantity { get; set; }
        public decimal Price { get; set; }
        public string? Notes { get; set; }
        public string? ProductName { get; set; }
        public string? ProductImageUrl { get; set; }
    }
}
