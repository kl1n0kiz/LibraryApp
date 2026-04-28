namespace LibraryApi.DTOs;

public class GenreDto
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public int BooksCount { get; set; }
}

public class CreateGenreDto
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
}

public class UpdateGenreDto
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
}
