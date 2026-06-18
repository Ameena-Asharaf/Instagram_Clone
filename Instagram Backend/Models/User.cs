using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Instagram_Api.Models
{
    [Table("tbl_users")]
    public class User
    {
        [Key]
        [Column("user_id")]
        public int UserId { get; set; }

        [Column("username")]
        public string Username { get; set; } = string.Empty;

        [Column("password_hash")]
        public string PasswordHash { get; set; } = string.Empty;

        [Column("profile_pic_url")]
        public string? ProfilePicUrl { get; set; }

        [Column("bio")]
        public string? Bio { get; set; }

        [Column("Email_id")] // Matches your specific capital E and underscore
        public string EmailId { get; set; } = string.Empty;

        [Column("Full_Name")] // Matches your capital F and N with underscore
        public string? FullName { get; set; }

        [Column("gender")]
        public string? Gender { get; set; }

        [Column("is_private")]
        public int IsPrivate { get; set; } = 0; // Stored as INT (0 = Public, 1 = Private)

        [Column("dob")]
        public DateTime? Dob { get; set; } // Added to match signup procedure

        [Column("account_status")]
        public string AccountStatus { get; set; } = "ACTIVE"; // Added to match signup procedure

        [Column("created_at")]
        public DateTime CreatedAt { get; set; } = DateTime.Now;

        [Column("updated_at")]
        public DateTime UpdatedAt { get; set; } = DateTime.Now;
    }
}