using System.ComponentModel.DataAnnotations;

namespace LibraryApi.Models;

public class Book
{
    public int Id { get; set; }
    
    [Required]
    [MaxLength(200)]
    public string Title { get; set; } = string.Empty;
    
    public int AuthorId { get; set; }
    public Author? Author { get; set; }
    
    public int? PublishYear { get; set; }
    
    [MaxLength(20)]
    public string? ISBN { get; set; }
    
    public int GenreId { get; set; }
    public Genre? Genre { get; set; }
    
    public int QuantityInStock { get; set; }
}
