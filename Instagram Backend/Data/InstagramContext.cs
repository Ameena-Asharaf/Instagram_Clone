using Microsoft.EntityFrameworkCore;
using Instagram_Api.Models;

namespace Instagram_Api.Data
{
    public class InstagramContext : DbContext
    {
        // 1. The constructor passes your appsettings connection string into the Entity Framework Core engine
        public InstagramContext(DbContextOptions<InstagramContext> options) : base(options)
        {
        }

        // 2. These DbSets act as your live C# data gateways for queries and Stored Procedures
        public DbSet<User> Users { get; set; }
        public DbSet<Post> Posts { get; set; }
    

    // 3. This method runs when the database connection boots up
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
    }
}

}