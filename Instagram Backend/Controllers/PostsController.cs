using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Data.SqlClient;
using Instagram_Api.Data;

namespace Instagram_Api.Controllers
{
    [ApiController]
    [Route("api/[controller]")] // 🌐 URL Resource Prefix: api/posts
    public class PostsController : ControllerBase
    {
        private readonly InstagramContext _context;

        public PostsController(InstagramContext context)
        {
            _context = context;
        }

        // Helper method to eliminate duplicate execution code across actions
        private async Task<IActionResult> ExecutePostActionAsync(int userId, string action, PostRequestDto request)
        {
            try
            {
                string sql = "EXEC proc_post_action @p_user_id, @p_caption, @p_hide_likes, @p_allow_comments, @p_post_id, @p_action,@p_file_url, @p_file_type";

                var parameters = new[] {
                    new SqlParameter("@p_user_id", userId),
                    new SqlParameter("@p_caption", request.Caption ?? (object)DBNull.Value),
                    new SqlParameter("@p_hide_likes", request.HideLikes),
                    new SqlParameter("@p_allow_comments", request.AllowComments),
                    new SqlParameter("@p_post_id", request.PostId ?? (object)DBNull.Value),
                    new SqlParameter("@p_action", action),
                    new SqlParameter("@p_file_url", request.FileUrl ?? (object)DBNull.Value),
                    new SqlParameter("@p_file_type", request.FileType ?? (object)DBNull.Value)
                };

                var dbResponse = await _context.Database
                    .SqlQueryRaw<SpPostResult>(sql, parameters)
                    .ToListAsync();

                var result = dbResponse.FirstOrDefault();

                if (result != null && result.Status_Code == "ERROR")
                {
                    return BadRequest(new { status = result.Status_Code, message = result.Message });
                }

                return Ok(new { 
                    status = "SUCCESS", 
                    message = result?.Message ?? "Action executed successfully!",
                    targetPostId = result?.Target_Post_Id
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new { status = "ERROR", message = $"Post '{action}' pipeline failed", error = ex.Message });
            }
        }

        // 📸 1. CREATE POST
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] PostRequestDto request)
        {
            return await ExecutePostActionAsync(request.UserId, "create", request);
        }

        // 📝 2. UPDATE POST
        [HttpPut("update")]
        public async Task<IActionResult> Update([FromBody] PostRequestDto request)
        {
            if (request.PostId == null) return BadRequest(new { status = "ERROR", message = "PostId is required for updates." });
            return await ExecutePostActionAsync(request.UserId, "update", request);
        }

        // 📦 3. ARCHIVE POST
        [HttpPut("archive")]
        public async Task<IActionResult> Archive([FromBody] PostRequestDto request)
        {
            if (request.PostId == null) return BadRequest(new { status = "ERROR", message = "PostId is required to archive." });
            return await ExecutePostActionAsync(request.UserId, "archive", request);
        }

        // 🔓 4. UNARCHIVE POST
        [HttpPut("unarchive")]
        public async Task<IActionResult> Unarchive([FromBody] PostRequestDto request)
        {
            if (request.PostId == null) return BadRequest(new { status = "ERROR", message = "PostId is required to unarchive." });
            return await ExecutePostActionAsync(request.UserId, "unarchive", request);
        }

        // 🗑️ 5. DELETE POST
        [HttpDelete("delete")]
        public async Task<IActionResult> Delete([FromBody] PostRequestDto request)
        {
            if (request.PostId == null) return BadRequest(new { status = "ERROR", message = "PostId is required for deletion." });
            return await ExecutePostActionAsync(request.UserId, "delete", request);
        }
        //FEED 
        // HTTP GET: api/posts/feed
        [HttpGet("feed")]
        public async Task<IActionResult> GetFeed()
        {
            try
            {
                string sql = "EXEC proc_post_get_feed";

                // ⚡ Query the database and automatically map rows into our feed model list
                var feedData = await _context.Database
                    .SqlQueryRaw<PostFeedResponseDto>(sql)
                    .ToListAsync();

                // Return the clean list directly to React!
                return Ok(new { 
                    status = "SUCCESS", 
                    count = feedData.Count, 
                    data = feedData 
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new { status = "ERROR", message = "Failed to load feed layout", error = ex.Message });
            }
        }
    }

    // 📦 Direct Map for Stored Procedure Outputs
    public class SpPostResult
    {
        public string Status_Code { get; set; } = string.Empty;
        public string Message { get; set; } = string.Empty;
        public int? Target_Post_Id { get; set; }
    }

    // 📦 Unified Data Transfer Object (DTO) matching your SP variables
    public class PostRequestDto
    {
        public int UserId { get; set; }
        public int? PostId { get; set; }
        public string? Caption { get; set; }
        public bool HideLikes { get; set; } = false;      // Maps cleanly to SQL BIT
        public bool AllowComments { get; set; } = true;   // Maps cleanly to SQL BIT
        public string? FileUrl { get; set; } 
        public string? FileType { get; set; } = "image";
        
    }
    // 📦 Blueprint mapping the joined database results for the user interface
    public class PostFeedResponseDto
    {
        public int PostId { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; } = string.Empty;
        public string? Caption { get; set; }
        public bool HideLikes { get; set; }
        public bool AllowComments { get; set; }
        public DateTime CreatedAt { get; set; }
        public string? FileUrl { get; set; } 
        public string? FileType { get; set; } = "image";
    }
    
    
}