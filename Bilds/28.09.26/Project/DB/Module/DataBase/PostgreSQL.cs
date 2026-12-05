



using Npgsql;


namespace DB;


class PostgreSQL: IDB{
    /// <summary> Подключение к БД </summary>
    private readonly NpgsqlConnection Con; 


    public PostgreSQL( Config config ){
        Console.WriteLine($"Config for DataBase: \n\t{config}");

        Con = new NpgsqlConnection(config.ToString());
        Con.Open(); 
    }

    /// ============================ Работа с пользователем ============================ ///

    /// <summary> Проверка логина на существование </summary>
    /// <param name="login"> Логин </param>
    /// <returns> true - логин существует; false - логин не существует </returns>
    /// <exception cref="ArgumentException"> 
    /// Исключение подымаемое если логин не корректен 
    /// </exception>
    /// <exception cref="Exception"> 
    /// Исключение подымаемое если логин не удалось проверить наличие логина в БД
    /// </exception>
    public async Task<bool> ExistLogin(string login){
        using var command = new NpgsqlCommand(
            """
            SELECT EXISTS(
                SELECT TRUE FROM users
                WHERE users.login = @login
            );
            """, this.Con
        );
        if(Functions.CheckSqlInjection(login))
            throw new ArgumentException("Login is not correct", nameof(login)); 

        command.Parameters.AddWithValue("@login", login);

        object? res = await command.ExecuteScalarAsync(); 
        if(res == null) throw new Exception();

        return Convert.ToBoolean(res); 
    }

    /// <summary> Регистрация пользователя </summary>
    /// <param name="new_user"> Объект пользователя </param>
    public async Task CreateUser(Data.User new_user){
        using var command = new NpgsqlCommand(
            """
            INSERT INTO users (login, name, password_hash, email)
            VALUES (
                @login, @name, @password_hash, @email
            );
            """, this.Con
        );
        command.Parameters.AddWithValue("@login", new_user.Login);
        command.Parameters.AddWithValue("@name", new_user.Name);
        command.Parameters.AddWithValue("@password_hash", new_user.HashPassword);
        command.Parameters.AddWithValue("@email", new_user.Email);

        await command.ExecuteNonQueryAsync();   
    }

    /// <summary> Получение пользователя по логину </summary>
    /// <param name="login"> Логин пользователя </param>
    /// <returns> null - пользователь не найден </returns>
    public async Task<Data.User?> GetUser(string login){
        using var command = new NpgsqlCommand(
            """
            SELECT * FROM users
                WHERE login = @login;
            """, this.Con
        );
        if(Functions.CheckSqlInjection(login)) return null; 
        command.Parameters.AddWithValue("@login", login);

        await using var reader = await command.ExecuteReaderAsync();
        if (!await reader.ReadAsync()) return null;

        return new Data.User (
            reader.GetInt64(reader.GetOrdinal("id")),
            reader.GetString(reader.GetOrdinal("login")),
            reader.GetString(reader.GetOrdinal("name")),
            reader.GetString(reader.GetOrdinal("password_hash")),
            reader.GetString(reader.GetOrdinal("email"))
        ); 
    }

    /// ============================ Работа с пользователем ============================ ///

    /// <summary> Анигиляция БД </summary>
    public void Dispose() {
        Console.WriteLine("Disposing PostgreSQL connection...");
        Con.Dispose(); 
    }

    /// <summary> Анигиляция БД ассинхронно </summary>
    public async ValueTask DisposeAsync(){
        await Con.DisposeAsync(); 
    }
}
