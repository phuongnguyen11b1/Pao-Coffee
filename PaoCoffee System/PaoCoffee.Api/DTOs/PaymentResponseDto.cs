namespace PaoCoffee.Api.DTOs
{
    public class PaymentResponseDto
    {
        public int PaymentID { get; set; }
        public int OrderID { get; set; }
        public decimal Amount { get; set; }
        public string PaymentMethod { get; set; }
        public string PaymentStatus { get; set; }
        public string? QRCode { get; set; }
        public string? BankAccount { get; set; }
        public string? BankName { get; set; }
        public DateTime CreatedAt { get; set; }
    }
} 