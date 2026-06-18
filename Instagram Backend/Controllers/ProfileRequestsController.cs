using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Data.SqlClient;
using System.Data;
using Instagram_Api.Data;

namespace Instagram_Api.Controllers
{
    [ApiController]
    [Route("api/[controller]")] // 🌐 Base Route: api/profilerequests
    public class ProfileRequestsController : ControllerBase
    {
        private readonly InstagramContext _context;

        public ProfileRequestsController(InstagramContext context)
        {
            _context = context;
        }

        // 📝 HTTP POST: api/profilerequests/action
        [HttpPost("action")]
        public async Task<IActionResult> HandleFollowAction([FromBody] ProfileRequestActionDto request)
        {
            try
            {
                // Formats string inputs to uppercase to match 'SEND', 'ACCEPT', 'REJECT', 'CANCEL'
                string uppercaseAction = request.ActionType.ToUpper().Trim();

                string sql = "EXEC proc_profile_request_action @p_actor_id, @p_target_id, @p_action_type";

                var parameters = new[]
                {
                    new SqlParameter("@p_actor_id", request.ActorId),
                    new SqlParameter("@p_target_id", request.TargetId),
                    new SqlParameter("@p_action_type", uppercaseAction)
                };

                // Executes the SP and maps ONLY to the lean status columns
                var dbResponse = await _context.Database
                    .SqlQueryRaw<SpProfileRequestResult>(sql, parameters)
                    .ToListAsync();

                var result = dbResponse.FirstOrDefault();

                // Intercept both custom validation 'ERROR' states and safety 'WARNING' system responses
                if (result != null && (result.Status_Code == "ERROR" || result.Status_Code == "WARNING"))
                {
                    return BadRequest(new { status = result.Status_Code, message = result.Message });
                }

                return Ok(new
                {
                    status = result?.Status_Code ?? "SUCCESS",
                    message = result?.Message ?? "Relationship action completed successfully."
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new
                    { status = "ERROR", message = "Relationship routing pipeline failed", error = ex.Message });
            }
        }

        // 🔍 HTTP GET: api/profilerequests/{userId}/followers
        [HttpGet("{userId}/followers")]
        public async Task<IActionResult> GetFollowers(int userId)
        {
            try
            {
                string sql = "EXEC proc_get_follows @p_user_id, @p_list_type";
                var parameters = new[]
                {
                    new SqlParameter("@p_user_id", userId),
                    new SqlParameter("@p_list_type", "followers")
                };

                var followersList = await _context.Database
                    .SqlQueryRaw<FollowUserDto>(sql, parameters)
                    .ToListAsync();

                return Ok(new { status = "SUCCESS", count = followersList.Count, data = followersList });
            }
            catch (Exception ex)
            {
                return BadRequest(new { status = "ERROR", message = "Failed to load followers", error = ex.Message });
            }
        }

        // 🔍 HTTP GET: api/profilerequests/{userId}/following
        [HttpGet("{userId}/following")]
        public async Task<IActionResult> GetFollowing(int userId)
        {
            try
            {
                string sql = "EXEC proc_get_follows @p_user_id, @p_list_type";
                var parameters = new[]
                {
                    new SqlParameter("@p_user_id", userId),
                    new SqlParameter("@p_list_type", "following")
                };

                var followingList = await _context.Database
                    .SqlQueryRaw<FollowUserDto>(sql, parameters)
                    .ToListAsync();

                return Ok(new { status = "SUCCESS", count = followingList.Count, data = followingList });
            }
            catch (Exception ex)
            {
                return BadRequest(new
                    { status = "ERROR", message = "Failed to load following list", error = ex.Message });
            }
        }
    }


    // 📦 Input Container DTO (What arrives from Bruno)
    public class ProfileRequestActionDto
    {
        public int ActorId { get; set; }
        public int TargetId { get; set; }
        public string ActionType { get; set; } = string.Empty; // SEND, ACCEPT, REJECT, CANCEL
    }

    // 📦 Lean Database Mapping Class (Matches your SQL SELECT statements exactly!)
    public class SpProfileRequestResult
    {
        public string Status_Code { get; set; } = string.Empty;
        public string Message { get; set; } = string.Empty;
    }

    public class FollowUserDto
    {
        public int UserId { get; set; }
        public string? Username { get; set; }
        public string? FullName { get; set; }
        public string? ProfilePicUrl { get; set; }
    }
}
    
