namespace PaoCoffee.Api.Dtos
{
    public class ProductCreateDto
    {
        public string Name { get; set; }
        public decimal Price { get; set; }
        public int CategoryID { get; set; }
        public string? ImageURL { get; set; }
        public bool BestSeller { get; set; }
    }
}