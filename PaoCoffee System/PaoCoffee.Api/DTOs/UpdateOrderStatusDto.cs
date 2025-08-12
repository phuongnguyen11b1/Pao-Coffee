namespace PaoCoffee.Api.DTOs
{
    public class UpdateOrderStatusDto
    {
        public int OrderID { get; set; }
        public string Status { get; set; }
        public string? TimeField { get; set; }
    }
}
