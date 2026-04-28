using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using LibraryApi.Data;
using LibraryApi.DTOs;
using LibraryApi.Models;

namespace LibraryApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class BooksController : ControllerBase
{
    private readonly LibraryDbContext _context;
    
    public BooksController(LibraryDbContext context)
    {
        _context = context;
    }
    
    [HttpGet]
    public async Task<ActionResult<IEnumerable<BookDto>>> GetBooks(
        [FromQuery] string? search = null,
        [FromQuery] int? authorId = null,
        [FromQuery] int? genreId = null)
    {
        var query = _context.Books
            .Include(b => b.Author)
            .Include(b => b.Genre)
            .AsQueryable();
        
        if (!string.IsNullOrWhiteSpace(search))
        {
            search = search.ToLower();
            query = query.Where(b => b.Title.ToLower().Contains(search));
        }
        
        if (authorId.HasValue)
        {
            query = query.Where(b => b.AuthorId == authorId.Value);
        }
        
        if (genreId.HasValue)
        {
            query = query.Where(b => b.GenreId == genreId.Value);
        }
        
        var books = await query
            .Select(b => new BookDto
            {
                Id = b.Id,
                Title = b.Title,
                AuthorId = b.AuthorId,
                AuthorName = b.Author != null ? b.Author.FirstName + " " + b.Author.LastName : "",
                PublishYear = b.PublishYear,
                ISBN = b.ISBN,
                GenreId = b.GenreId,
                GenreName = b.Genre != null ? b.Genre.Name : "",
                QuantityInStock = b.QuantityInStock
            })
            .ToListAsync();
        
        return Ok(books);
    }
    
    [HttpGet("{id}")]
    public async Task<ActionResult<BookDto>> GetBook(int id)
    {
        var book = await _context.Books
            .Include(b => b.Author)
            .Include(b => b.Genre)
            .Select(b => new BookDto
            {
                Id = b.Id,
                Title = b.Title,
                AuthorId = b.AuthorId,
                AuthorName = b.Author != null ? b.Author.FirstName + " " + b.Author.LastName : "",
                PublishYear = b.PublishYear,
                ISBN = b.ISBN,
                GenreId = b.GenreId,
                GenreName = b.Genre != null ? b.Genre.Name : "",
                QuantityInStock = b.QuantityInStock
            })
            .FirstOrDefaultAsync(b => b.Id == id);
        
        if (book == null)
            return NotFound(new { message = "Book not found" });
        
        return Ok(book);
    }
    
    [HttpPost]
    public async Task<ActionResult<BookDto>> CreateBook([FromBody] CreateBookDto createDto)
    {
        var author = await _context.Authors.FindAsync(createDto.AuthorId);
        if (author == null)
            return BadRequest(new { message = "Author not found" });
        
        var genre = await _context.Genres.FindAsync(createDto.GenreId);
        if (genre == null)
            return BadRequest(new { message = "Genre not found" });
        
        if (!string.IsNullOrWhiteSpace(createDto.ISBN))
        {
            var existingBook = await _context.Books.FirstOrDefaultAsync(b => b.ISBN == createDto.ISBN);
            if (existingBook != null)
                return BadRequest(new { message = "Книга с таким ISBN уже существует" });
        }
        
        var book = new Book
        {
            Title = createDto.Title,
            AuthorId = createDto.AuthorId,
            PublishYear = createDto.PublishYear,
            ISBN = createDto.ISBN,
            GenreId = createDto.GenreId,
            QuantityInStock = createDto.QuantityInStock
        };
        
        _context.Books.Add(book);
        await _context.SaveChangesAsync();
        
        var bookDto = new BookDto
        {
            Id = book.Id,
            Title = book.Title,
            AuthorId = book.AuthorId,
            AuthorName = author.FirstName + " " + author.LastName,
            PublishYear = book.PublishYear,
            ISBN = book.ISBN,
            GenreId = book.GenreId,
            GenreName = genre.Name,
            QuantityInStock = book.QuantityInStock
        };
        
        return CreatedAtAction(nameof(GetBook), new { id = book.Id }, bookDto);
    }
    
    [HttpPut("{id}")]
    public async Task<IActionResult> UpdateBook(int id, [FromBody] UpdateBookDto updateDto)
    {
        var book = await _context.Books.FindAsync(id);
        if (book == null)
            return NotFound(new { message = "Book not found" });
        
        var author = await _context.Authors.FindAsync(updateDto.AuthorId);
        if (author == null)
            return BadRequest(new { message = "Author not found" });
        
        var genre = await _context.Genres.FindAsync(updateDto.GenreId);
        if (genre == null)
            return BadRequest(new { message = "Genre not found" });
        
        book.Title = updateDto.Title;
        book.AuthorId = updateDto.AuthorId;
        book.PublishYear = updateDto.PublishYear;
        book.ISBN = updateDto.ISBN;
        book.GenreId = updateDto.GenreId;
        book.QuantityInStock = updateDto.QuantityInStock;
        
        await _context.SaveChangesAsync();
        
        return Ok(new { message = "Book updated successfully" });
    }
    
    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteBook(int id)
    {
        var book = await _context.Books.FindAsync(id);
        if (book == null)
            return NotFound(new { message = "Book not found" });
        
        _context.Books.Remove(book);
        await _context.SaveChangesAsync();
        
        return Ok(new { message = "Book deleted successfully" });
    }
}
