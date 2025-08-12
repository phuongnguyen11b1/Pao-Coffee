namespace PaoCoffee.Api.Dtos
{
    public class ProductDto
    {
        public int ProductID { get; set; }
        public string Name { get; set; }
        public double Price { get; set; }
        public string? ImageURL { get; set; }
        public bool BestSeller { get; set; }

    }
}