



using Konscious.Security.Cryptography;
using System.Security.Cryptography;
using System.Text;


namespace DB;


/// <summary> Стат класс для функций работающих с данными в/из БД </summary>
public static partial class Functions{
    /// <summary> Получение хеша </summary>
    /// <param name="str"> Строка по которой делаем хеш </param>
    /// <returns> Хеш </returns>
    public static async Task<string> Hash(string str) {
        byte[] salt = RandomNumberGenerator.GetBytes(16); // 16

        using var argon2 = new Argon2id(Encoding.UTF8.GetBytes(str)) {
            Salt = salt,             // Соль для хеширования
            DegreeOfParallelism = 2, // Количество параллельных потоков
            Iterations = 4,          // Количество итераций алгоритма
            MemorySize = 1024        // Используемая память в KiB (1 MiB)
        };

        // Вычисляем хеш пароля размером 32 байта.
        byte[] hash = await argon2.GetBytesAsync(32); // 32

        // Создаём массив для объединения соли и хеша и конвертируем его в строку
        return Convert.ToBase64String([..salt, ..hash]);
    }

    /// <summary> Проверка что пароль соответствует хешу </summary>
    /// <param name="password"> Пароль </param>
    /// <param name="hash"> Хеш пароля </param>
    /// <returns>true - соответствует; false - не соответствует </returns>
    public static async Task<bool> Hash(string password, string hash){
        byte[] salt;
        byte[] expectedHash;

        try{
            byte[] data = Convert.FromBase64String(hash);
            if (data.Length != 48)  return false;
            salt = data[..16];
            expectedHash = data[16..];
        }
        catch{ return false; }

        // Повторно вычисляем хеш введённого пароля
        using var argon2 = new Argon2id(Encoding.UTF8.GetBytes(password)) {
            Salt = salt,
            DegreeOfParallelism = 2,
            Iterations = 4,
            MemorySize = 1024
        };
        byte[] actualHash = await argon2.GetBytesAsync(32);

        return CryptographicOperations.FixedTimeEquals( actualHash, expectedHash );
    }
}