using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using LibraryApi.Data;
using LibraryApi.DTOs;
using LibraryApi.Models;

namespace LibraryApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class GenresController : ControllerBase
{
    private readonly LibraryDbContext _context;
    
    public GenresController(LibraryDbContext context)
    {
        _context = context;
    }
    
    [HttpGet]
    public async Task<ActionResult<IEnumerable<GenreDto>>> GetGenres()
    {
        var genres = await _context.Genres
            .Select(g => new GenreDto
            {
                Id = g.Id,
                Name = g.Name,
                Description = g.Description,
                BooksCount = g.Books.Count
            })
            .ToListAsync();
        
        return Ok(genres);
    }
    
    [HttpGet("{id}")]
    public async Task<ActionResult<GenreDto>> GetGenre(int id)
    {
        var genre = await _context.Genres
            .Select(g => new GenreDto
            {
                Id = g.Id,
                Name = g.Name,
                Description = g.Description,
                BooksCount = g.Books.Count
            })
            .FirstOrDefaultAsync(g => g.Id == id);
        
        if (genre == null)
            return NotFound(new { message = "Genre not found" });
        
        return Ok(genre);
    }
    
    [HttpPost]
    public async Task<ActionResult<GenreDto>> CreateGenre([FromBody] CreateGenreDto createDto)
    {
        var existingGenre = await _context.Genres
            .FirstOrDefaultAsync(g => g.Name.ToLower() == createDto.Name.ToLower());
        
        if (existingGenre != null)
            return BadRequest(new { message = "Genre with this name already exists" });
        
        var genre = new Genre
        {
            Name = createDto.Name,
            Description = createDto.Description
        };
        
        _context.Genres.Add(genre);
        await _context.SaveChangesAsync();
        
        var genreDto = new GenreDto
        {
            Id = genre.Id,
            Name = genre.Name,
            Description = genre.Description,
            BooksCount = 0
        };
        
        return CreatedAtAction(nameof(GetGenre), new { id = genre.Id }, genreDto);
    }
    
    [HttpPut("{id}")]
    public async Task<IActionResult> UpdateGenre(int id, [FromBody] UpdateGenreDto updateDto)
    {
        var genre = await _context.Genres.FindAsync(id);
        if (genre == null)
            return NotFound(new { message = "Genre not found" });
        
        var existingGenre = await _context.Genres
            .FirstOrDefaultAsync(g => g.Name.ToLower() == updateDto.Name.ToLower() && g.Id != id);
        
        if (existingGenre != null)
            return BadRequest(new { message = "Genre with this name already exists" });
        
        genre.Name = updateDto.Name;
        genre.Description = updateDto.Description;
        
        await _context.SaveChangesAsync();
        
        return Ok(new { message = "Genre updated successfully" });
    }
    
    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteGenre(int id)
    {
        var genre = await _context.Genres
            .Include(g => g.Books)
            .FirstOrDefaultAsync(g => g.Id == id);
        
        if (genre == null)
            return NotFound(new { message = "Genre not found" });
        
        if (genre.Books.Any())
            return BadRequest(new { message = "Cannot delete genre with existing books" });
        
        _context.Genres.Remove(genre);
        await _context.SaveChangesAsync();
        
        return Ok(new { message = "Genre deleted successfully" });
    }
}
