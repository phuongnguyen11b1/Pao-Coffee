using Microsoft.EntityFrameworkCore;

namespace PaoCoffee.Api.Models
{
    public class PaoCoffeeDbContext : DbContext
    {
        public PaoCoffeeDbContext(DbContextOptions<PaoCoffeeDbContext> options) : base(options) { }

        public DbSet<User> Users { get; set; }
        public DbSet<Category> Categories { get; set; }
        public DbSet<Product> Products { get; set; }
        public DbSet<Table> Tables { get; set; }
        public DbSet<Order> Orders { get; set; }
        public DbSet<OrderDetail> OrderDetails { get; set; }
        public DbSet<Payment> Payments { get; set; }
        public DbSet<Statistic> Statistic { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);
        }
    }
}