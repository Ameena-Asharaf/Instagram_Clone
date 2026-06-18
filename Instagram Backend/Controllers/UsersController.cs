using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Data.SqlClient; 
using Instagram_Api.Data;
using Instagram_Api.Models;

namespace Instagram_Api.Controllers
{
    [ApiController]
    [Route("api/[controller]")] 
    public class UsersController : ControllerBase
    {
        private readonly InstagramContext _context;

        public UsersController(InstagramContext context)
        {
            _context = context;
        }

        // 📝 HTTP POST: api/users/signup
        [HttpPost("signup")]
        public async Task<IActionResult> Signup([FromBody] SignupRequest request)
        {
            try
            {
                string sql = "EXEC proc_auth_signup @p_username, @p_mobile_or_email, @p_password_hash, @p_full_name, @p_dob";
        
                var parameters = new[] {
                    new SqlParameter("@p_username", request.Username),
                    new SqlParameter("@p_mobile_or_email", request.MobileOrEmail),
                    new SqlParameter("@p_password_hash", request.Password), 
                    new SqlParameter("@p_full_name", request.FullName),
                    new SqlParameter("@p_dob", request.Dob)
                };

                var dbResponse = await _context.Database
                    .SqlQueryRaw<SpAuthResult>(sql, parameters)
                    .ToListAsync();

                var result = dbResponse.FirstOrDefault();

                if (result != null && result.Status_Code == "ERROR")
                {
                    return BadRequest(new { status = result.Status_Code, message = result.Message });
                }

                return Ok(new { status = "SUCCESS", message = result?.Message ?? "Account created successfully!" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { status = "ERROR", message = "Signup pipeline crashed", error = ex.Message });
            }
        }
        
        // 🔑 HTTP POST: api/users/login
        [HttpPost("login")] 
        public async Task<IActionResult> Login([FromBody] LoginRequest request)
        {
            try
            {
                string sql = "EXEC proc_auth_login @p_username_or_email, @p_password";
            
                var parameters = new[] {
                    new SqlParameter("@p_username_or_email", request.UsernameOrEmail),
                    new SqlParameter("@p_password", request.Password)
                };

                // ⚡ Dynamically execute and read validation results from proc_auth_login
                var dbResponse = await _context.Database
                    .SqlQueryRaw<SpAuthResult>(sql, parameters)
                    .ToListAsync();

                var result = dbResponse.FirstOrDefault();

                if (result != null && result.Status_Code == "ERROR")
                {
                    // Catches things like "Incorrect Password" or "User Not Found" from your SP!
                    return BadRequest(new { status = result.Status_Code, message = result.Message });
                }

                return Ok(new { status = "SUCCESS", message = result?.Message ?? "Logged in successfully!" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { status = "ERROR", message = "Login pipeline crashed", error = ex.Message });
            }
        }
        
        // 🚪 HTTP POST: api/users/logout
        [HttpPost("logout")] 
        public async Task<IActionResult> Logout([FromBody] LogoutRequest request)
        {
            try
            {
                string sql = "EXEC proc_auth_logout @p_user_id";

                var parameters = new[] {
                    new SqlParameter("@p_user_id", request.UserId)
                };

                // ⚡ Execute the logout routine tracking
                var dbResponse = await _context.Database
                    .SqlQueryRaw<SpAuthResult>(sql, parameters)
                    .ToListAsync();

                var result = dbResponse.FirstOrDefault();

                if (result != null && result.Status_Code == "ERROR")
                {
                    return BadRequest(new { status = result.Status_Code, message = result.Message });
                }

                return Ok(new { status = "SUCCESS", message = result?.Message ?? "Logged out successfully!" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { status = "ERROR", message = "Logout pipeline crashed", error = ex.Message });
            }
        }
    }

    // 📦 Shared communication payload models
    public class SpAuthResult
    {
        public string Status_Code { get; set; } = string.Empty;
        public string Message { get; set; } = string.Empty;
    }

    public class SignupRequest
    {
        [Required(AllowEmptyStrings = false)]
        public string Username { get; set; } = string.Empty;
        [Required(AllowEmptyStrings = false)]
        public string MobileOrEmail { get; set; } = string.Empty;
        [Required(AllowEmptyStrings = false)]
        public string Password { get; set; } = string.Empty;
        [Required(AllowEmptyStrings = false)]
        public string FullName { get; set; } = string.Empty;
        
        public DateTime Dob { get; set; }
    }

    public class LoginRequest
    {
        [Required(AllowEmptyStrings = false)]
        public string UsernameOrEmail { get; set; } = string.Empty;
        [Required(AllowEmptyStrings = false)]
        public string Password { get; set; } = string.Empty;
    }

    public class LogoutRequest
    {
        [Required(AllowEmptyStrings = false)]
        public int UserId { get; set; }
    }
}