



namespace DB;


/// <summary>
/// Публичный интерфейс для БД
/// </summary>
public interface IDB: IDisposable, IAsyncDisposable {
    /// ============================ Работа с пользователем ============================ ///

    /// <summary> Проверка логина на существование </summary>
    /// <param name="login"> Логин </param>
    /// <returns> true - логин существует; false - логин не существует </returns>
    public Task<bool> ExistLogin(string login); 

    /// <summary> Регистрация пользователя </summary>
    /// <param name="new_user"> Объект пользователя </param>
    public Task CreateUser(Data.User new_user);

    /// <summary> Получение пользователя по логину </summary>
    /// <param name="login"> Логин пользователя </param>
    /// <returns> null - пользователь не найден </returns>
    public Task<Data.User?> GetUser(string login); 

    /// ============================ Работа с пользователем ============================ ///
}

