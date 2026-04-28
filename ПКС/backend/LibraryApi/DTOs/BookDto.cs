namespace LibraryApi.DTOs;

public class BookDto
{
    public int Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public int AuthorId { get; set; }
    public string AuthorName { get; set; } = string.Empty;
    public int? PublishYear { get; set; }
    public string? ISBN { get; set; }
    public int GenreId { get; set; }
    public string GenreName { get; set; } = string.Empty;
    public int QuantityInStock { get; set; }
}

public class CreateBookDto
{
    public string Title { get; set; } = string.Empty;
    public int AuthorId { get; set; }
    public int? PublishYear { get; set; }
    public string? ISBN { get; set; }
    public int GenreId { get; set; }
    public int QuantityInStock { get; set; }
}

public class UpdateBookDto
{
    public string Title { get; set; } = string.Empty;
    public int AuthorId { get; set; }
    public int? PublishYear { get; set; }
    public string? ISBN { get; set; }
    public int GenreId { get; set; }
    public int QuantityInStock { get; set; }
}
