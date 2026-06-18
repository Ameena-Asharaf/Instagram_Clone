using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Instagram_Api.Models
{
    [Table("tbl_posts")] // 🔗 Maps this class directly to your SQL table
    public class Post
    {
        [Key]
        [Column("post_id")] // 🎯 Maps C# PostId to SQL post_id column
        public int PostId { get; set; }

        [Column("user_id")]
        public int UserId { get; set; }

        [Column("caption")]
        public string? Caption { get; set; } // Nullable because captions are optional

        [Column("hide_likes")]
        public bool HideLikes { get; set; } = false; // BIT maps seamlessly to bool

        [Column("allow_comments")]
        public bool AllowComments { get; set; } = true; // BIT maps seamlessly to bool

        [Column("created_at")]
        public DateTime CreatedAt { get; set; } = DateTime.Now;

        [Column("post_status")]
        public string PostStatus { get; set; } = "active"; // Defaults to match your stored procedure!

        // ==========================================
        // 🌟 THE LINK BACK TO USER
        // ==========================================
        [ForeignKey("UserId")]
        public User User { get; set; } = null!; // Shortcut navigation property to grab owner data
    }
}
