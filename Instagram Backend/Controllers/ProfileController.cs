using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Data.SqlClient;
using System.Data;
using Instagram_Api.Data;

namespace Instagram_Api.Controllers
{
    [ApiController]
    [Route("api/[controller]")] // 🌐 Base Route: api/profile
    public class ProfileController : ControllerBase
    {
        private readonly InstagramContext _context;

        public ProfileController(InstagramContext context)
        {
            _context = context;
        }

        // 📝 HTTP PUT: api/profile/update
        [HttpPut("update")]
        public async Task<IActionResult> UpdateProfile([FromBody] ProfileUpdateRequestDto request)
        {
            try
            {
                // Matches your exact Stored Procedure parameters
                string sql = "EXEC proc_profile_action @p_user_id, @p_username, @p_full_name, @p_bio, @p_profile_pic_url, @p_password_hash";

                var parameters = new[] {
                    new SqlParameter("@p_user_id", request.UserId),
                    new SqlParameter("@p_username", request.Username ?? (object)DBNull.Value),
                    new SqlParameter("@p_full_name", request.FullName ?? (object)DBNull.Value),
                    new SqlParameter("@p_bio", request.Bio ?? (object)DBNull.Value),
                    new SqlParameter("@p_profile_pic_url", request.ProfilePicUrl ?? (object)DBNull.Value),
                    new SqlParameter("@p_password_hash", request.PasswordHash ?? (object)DBNull.Value)
                };

                // Execute and catch the refreshed state data rows back from SQL Server
                var dbResponse = await _context.Database
                    .SqlQueryRaw<SpProfileActionResult>(sql, parameters)
                    .ToListAsync();

                var result = dbResponse.FirstOrDefault();

                // Catch integrity or validation constraint blocks (e.g. Username already taken)
                if (result != null && result.Status_Code == "ERROR")
                {
                    return BadRequest(new { status = result.Status_Code, message = result.Message });
                }

                return Ok(new { 
                    status = "SUCCESS", 
                    message = result?.Message ?? "Profile updated successfully!",
                    data = new {
                        userId = result?.user_id,
                        username = result?.username,
                        fullName = result?.full_name,
                        bio = result?.bio,
                        profilePicUrl = result?.profile_pic_url,
                        updatedAt = result?.updated_at
                    }
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new { status = "ERROR", message = "Profile update pipeline failed", error = ex.Message });
            }
        }
    }

    // 📦 Input Data Transfer Object (All profile properties are optional except UserId)
    public class ProfileUpdateRequestDto
    {
        public int UserId { get; set; }
        public string? Username { get; set; }
        public string? FullName { get; set; }
        public string? Bio { get; set; }
        public string? ProfilePicUrl { get; set; }
        public string? PasswordHash { get; set; }
    }

    // 📦 Database Layout Mapping Class for SQL Output Columns
    public class SpProfileActionResult
    {
        public string Status_Code { get; set; } = string.Empty;
        public string Message { get; set; } = string.Empty;
        public int? user_id { get; set; }
        public string? username { get; set; }
        public string? full_name { get; set; }
        public string? bio { get; set; }
        public string? profile_pic_url { get; set; }
        public DateTime? updated_at { get; set; }
    }
}