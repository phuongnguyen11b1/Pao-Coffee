using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace PaoCoffee.Api.Models
{
    public class Table
    {
        public int TableID { get; set; }
        public string Name { get; set; }
        public string Location { get; set; }
        public string QRCode { get; set; }
        public string Status { get; set; } = "Available";
        public DateTime CreatedAt { get; set; } = DateTime.Now;
        public ICollection<Order> Orders { get; set; } = new List<Order>();
    }
}