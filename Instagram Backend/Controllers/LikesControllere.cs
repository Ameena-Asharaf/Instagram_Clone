using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Data.SqlClient;
using Instagram_Api.Data;

namespace Instagram_Api.Controllers
{
    [ApiController]
    [Route("api/[controller]")] 
    public class LikesController : ControllerBase
    {
        private readonly InstagramContext _context;

        public LikesController(InstagramContext context)
        {
            _context = context;
        }

        // ❤️/🤍 HTTP POST: api/likes/action
        [HttpPost("action")]
        public async Task<IActionResult> HandleLikeAction([FromBody] LikeActionRequestDto request)
        {
            try
            {
                // 🎯 Maps perfectly to your explicit 3-parameter Stored Procedure name
                string sql = "EXEC proc_post_like_action @p_post_id, @p_user_id, @p_action_type";

                var parameters = new[] {
                    new SqlParameter("@p_post_id", request.PostId),
                    new SqlParameter("@p_user_id", request.UserId),
                    new SqlParameter("@p_action_type", request.ActionType.ToUpper()) // Forces 'LIKE' or 'UNLIKE'
                };

                var dbResponse = await _context.Database
                    .SqlQueryRaw<SpLikeResult>(sql, parameters)
                    .ToListAsync();

                var result = dbResponse.FirstOrDefault();

                if (result != null && (result.Status_Code == "ERROR" || result.Status_Code == "WARNING"))
                {
                    return BadRequest(new { status = result.Status_Code, message = result.Message });
                }

                return Ok(new { 
                    status = "SUCCESS", 
                    message = result?.Message ?? "Like updated successfully!",
                    currentStatus = result?.Current_Status // Returns 'LIKED' or 'UNLIKED' directly to React
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new { status = "ERROR", message = "Like processing crashed", error = ex.Message });
            }
        }
    }

    public class SpLikeResult
    {
        public string Status_Code { get; set; } = string.Empty;
        public string Message { get; set; } = string.Empty;
        public string Current_Status { get; set; } = string.Empty; 
    }

    public class LikeActionRequestDto
    {
        public int PostId { get; set; }
        public int UserId { get; set; }
        public string ActionType { get; set; } = string.Empty; // Client sends "LIKE" or "UNLIKE"
    }
}