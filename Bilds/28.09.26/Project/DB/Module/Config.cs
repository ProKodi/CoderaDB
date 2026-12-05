



namespace DB;


public record class Config{
    /// <summary> Хост </summary>
    public readonly string Host;

    /// <summary> Порт </summary>
    public readonly int Port; 

    /// <summary> Название БД </summary>
    public readonly string Database;

    /// <summary> Имя пользователя </summary>
    public readonly string Username;

    /// <summary> Пароль </summary>
    public readonly string Password;

    /// <summary>
    /// Создание конфига
    /// </summary>
    /// <param name="Host">Хост</param>
    /// <param name="Port">Порт</param>
    /// <param name="Database">Название БД</param>
    /// <param name="Username">Имя пользователя</param>
    /// <param name="Password">Пароль</param>
    /// <exception cref="ArgumentException">Исключение подымаемое если аргумент для конфига не корректен</exception>
    public Config(string Host, int Port, string Database, string Username, string Password){
        if(string.IsNullOrWhiteSpace(Host)) throw new ArgumentException("Host is null or empty", nameof(Host));
        this.Host = Host;

        if(Port <= 0) throw new ArgumentException("Port is less than or equal to zero", nameof(Port));
        this.Port = Port;

        if(string.IsNullOrWhiteSpace(Database)) 
            throw new ArgumentException("Database is null or empty", nameof(Database));
        this.Database = Database;

        if(string.IsNullOrWhiteSpace(Username)) 
            throw new ArgumentException("Username is null or empty", nameof(Username));
        this.Username = Username;

        if(string.IsNullOrWhiteSpace(Password)) 
            throw new ArgumentException("Password is null or empty", nameof(Password));
        this.Password = Password;
    }

    public override string ToString() => $"Host={Host};Port={Port};Database={Database};Username={Username};Password={Password}";
}
