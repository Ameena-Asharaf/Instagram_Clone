using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Data.SqlClient;
using System.Data;
using Instagram_Api.Data;

namespace Instagram_Api.Controllers
{
    [ApiController]
    [Route("api/[controller]")] // 🌐 Base Route: api/comments
    public class CommentsController : ControllerBase
    {
        private readonly InstagramContext _context;

        public CommentsController(InstagramContext context)
        {
            _context = context;
        }

        // 🔄 1. PRIVATE HELPER METHOD (Eliminates duplicate SQL execution blocks)
        private async Task<IActionResult> ExecuteCommentActionAsync(CommentActionRequestDto request, string action)
        {
            try
            {
                string sql = "EXEC proc_post_comment_action @p_user_id, @p_post_id, @p_comment_text, @p_comment_id, @p_parent_comment_id, @p_action";

                var parameters = new[] {
                    new SqlParameter("@p_user_id", request.UserId ?? (object)DBNull.Value),
                    new SqlParameter("@p_post_id", request.PostId),
                    new SqlParameter("@p_comment_text", request.CommentText ?? (object)DBNull.Value),
                    new SqlParameter("@p_comment_id", request.CommentId ?? (object)DBNull.Value),
                    new SqlParameter("@p_parent_comment_id", request.ParentCommentId ?? (object)DBNull.Value),
                    new SqlParameter("@p_action", action.ToLower()) // Safe, case-insensitive routing
                };

                var dbResponse = await _context.Database
                    .SqlQueryRaw<SpCommentMutationResult>(sql, parameters)
                    .ToListAsync();

                var result = dbResponse.FirstOrDefault();

                if (result != null && result.Status_Code == "ERROR")
                {
                    return BadRequest(new { status = result.Status_Code, message = result.Message });
                }

                return Ok(new { 
                    status = "SUCCESS", 
                    message = result?.Message ?? "Comment action executed successfully",
                    targetCommentId = result?.Target_Comment_Id
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new { status = "ERROR", message = $"Comment processing '{action}' pipeline failed", error = ex.Message });
            }
        }

        // 📝 2. HTTP POST: api/comments/action (Handles Add and Update ONLY)
        [HttpPost("action")]
        public async Task<IActionResult> HandleCommentAction([FromBody] CommentActionRequestDto request)
        {
            // 🛑 Safety Filter: Ban 'delete' strings from using this door!
            if (string.Equals(request.Action, "delete", StringComparison.OrdinalIgnoreCase))
            {
                return BadRequest(new { 
                    status = "ERROR", 
                    message = "The 'delete' action is forbidden on this route. Please use the semantic HTTP DELETE: api/comments/delete route instead." 
                });
            }

            // Forward safely to our private database engine
            return await ExecuteCommentActionAsync(request, request.Action);
        }

        // 🗑️ 3. HTTP DELETE: api/comments/delete (Handles Deletions ONLY)
        [HttpDelete("delete")]
        public async Task<IActionResult> DeleteComment([FromBody] CommentActionRequestDto request)
        {
            if (request.CommentId == null) 
            {
                return BadRequest(new { status = "ERROR", message = "CommentId is required for deletion." });
            }

            // Forcefully calls the helper method using the explicit "delete" action rule
            return await ExecuteCommentActionAsync(request, "delete");
        }

        // 👁️ 4. HTTP GET: api/comments/post/{postId} (Fetches structured stream layouts)
        [HttpGet("post/{postId}")]
        public async Task<IActionResult> GetPostComments([FromRoute] int postId)
        {
            try
            {
                string sql = "EXEC proc_post_comment_action @p_post_id = @postId, @p_action = 'view'";
                
                var parameter = new SqlParameter("@postId", postId);

                var commentStream = await _context.Database
                    .SqlQueryRaw<CommentQueryResponseDto>(sql, parameter)
                    .ToListAsync();

                return Ok(new { 
                    status = "SUCCESS", 
                    postId = postId,
                    count = commentStream.Count, 
                    data = commentStream 
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new { status = "ERROR", message = "Failed to pull comment thread layout", error = ex.Message });
            }
        }
    }

    // 📦 Model DTOs mapping input and output data parameters
    public class CommentActionRequestDto
    {
        public int? UserId { get; set; }
        public int PostId { get; set; }
        public string? CommentText { get; set; }
        public int? CommentId { get; set; }
        public int? ParentCommentId { get; set; }
        public string Action { get; set; } = "add"; 
    }

    public class SpCommentMutationResult
    {
        public string Status_Code { get; set; } = string.Empty;
        public string Message { get; set; } = string.Empty;
        public int? Target_Comment_Id { get; set; } // Matches unified INT output safely
    }

    public class CommentQueryResponseDto
    {
        public int CommentId { get; set; }
        public int? ParentCommentId { get; set; }
        public string CommentText { get; set; } = string.Empty;
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; } = string.Empty;
    }
}