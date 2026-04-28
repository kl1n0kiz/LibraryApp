using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using LibraryApi.Data;
using LibraryApi.DTOs;
using LibraryApi.Models;

namespace LibraryApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthorsController : ControllerBase
{
    private readonly LibraryDbContext _context;
    
    public AuthorsController(LibraryDbContext context)
    {
        _context = context;
    }
    
    [HttpGet]
    public async Task<ActionResult<IEnumerable<AuthorDto>>> GetAuthors()
    {
        var authors = await _context.Authors
            .Select(a => new AuthorDto
            {
                Id = a.Id,
                FirstName = a.FirstName,
                LastName = a.LastName,
                BirthDate = a.BirthDate,
                Country = a.Country,
                BooksCount = a.Books.Count
            })
            .ToListAsync();
        
        return Ok(authors);
    }
    
    [HttpGet("{id}")]
    public async Task<ActionResult<AuthorDto>> GetAuthor(int id)
    {
        var author = await _context.Authors
            .Select(a => new AuthorDto
            {
                Id = a.Id,
                FirstName = a.FirstName,
                LastName = a.LastName,
                BirthDate = a.BirthDate,
                Country = a.Country,
                BooksCount = a.Books.Count
            })
            .FirstOrDefaultAsync(a => a.Id == id);
        
        if (author == null)
            return NotFound(new { message = "Author not found" });
        
        return Ok(author);
    }
    
    [HttpPost]
    public async Task<ActionResult<AuthorDto>> CreateAuthor([FromBody] CreateAuthorDto createDto)
    {
        try
        {
            var existingAuthor = await _context.Authors
                .FirstOrDefaultAsync(a => a.FirstName.ToLower() == createDto.FirstName.ToLower() 
                               && a.LastName.ToLower() == createDto.LastName.ToLower()
                               && ((a.BirthDate == createDto.BirthDate) || (a.BirthDate == null && createDto.BirthDate == null)));
            
            if (existingAuthor != null)
                return BadRequest(new { message = "Автор с таким именем, фамилией и датой рождения уже существует" });
            
            var author = new Author
            {
                FirstName = createDto.FirstName,
                LastName = createDto.LastName,
                BirthDate = createDto.BirthDate,
                Country = createDto.Country
            };
            
            _context.Authors.Add(author);
            await _context.SaveChangesAsync();
            
            var authorDto = new AuthorDto
            {
                Id = author.Id,
                FirstName = author.FirstName,
                LastName = author.LastName,
                BirthDate = author.BirthDate,
                Country = author.Country,
                BooksCount = 0
            };
            
            return CreatedAtAction(nameof(GetAuthor), new { id = author.Id }, authorDto);
        }
        catch (DbUpdateException ex)
        {
            if (ex.InnerException?.Message.Contains("UNIQUE constraint failed") == true)
            {
                return BadRequest(new { message = "Автор с таким именем, фамилией и датой рождения уже существует" });
            }
            throw;
        }
    }
    
    [HttpPut("{id}")]
    public async Task<IActionResult> UpdateAuthor(int id, [FromBody] UpdateAuthorDto updateDto)
    {
        var author = await _context.Authors.FindAsync(id);
        if (author == null)
            return NotFound(new { message = "Author not found" });
        
        author.FirstName = updateDto.FirstName;
        author.LastName = updateDto.LastName;
        author.BirthDate = updateDto.BirthDate;
        author.Country = updateDto.Country;
        
        await _context.SaveChangesAsync();
        
        return Ok(new { message = "Author updated successfully" });
    }
    
    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteAuthor(int id)
    {
        var author = await _context.Authors
            .Include(a => a.Books)
            .FirstOrDefaultAsync(a => a.Id == id);
        
        if (author == null)
            return NotFound(new { message = "Author not found" });
        
        if (author.Books.Any())
            return BadRequest(new { message = "Cannot delete author with existing books" });
        
        _context.Authors.Remove(author);
        await _context.SaveChangesAsync();
        
        return Ok(new { message = "Author deleted successfully" });
    }
}
