



using System.Numerics;

namespace DB;


/// <summary> Стат классв котором определены типы с которыми может работать БД </summary>
public static partial class Data {
    /// <summary> Структура для хранения информации об пользователях </summary>
    public struct User{
        /// <summary> ID пользователя </summary>
        public readonly BigInteger? ID = null; 

        /// <summary> Логин пользователя </summary>
        public readonly string Login;

        /// <summary> Имя пользователя </summary>
        public readonly string Name;

        /// <summary> Хеш пароля </summary>
        public readonly string HashPassword;

        /// <summary> Почта пользователя </summary>
        public readonly string Email; 

        /// <summary> Создание объекта пользователя </summary>
        /// <param name="ID">ID пользователя</param>
        /// <param name="Login"> Логин пользователя </param>
        /// <param name="Name"> Имя пользователя </param>
        /// <param name="HashPassword"> Хеш пароля </param>
        /// <param name="Email"> Email пользователя </param>
        /// <exception cref="ArgumentException"> Исключение подымаемое если поданые данные не валидны </exception>
        public User( BigInteger? ID,  string Login, string Name, string HashPassword, string Email ) {
            this.ID = ID; 

            if(Functions.CheckSqlInjection(Login))
                throw new ArgumentException("Login have sql injection", nameof(Login)); 
            this.Login = Login; 

            if(Functions.CheckSqlInjection(Name))
                throw new ArgumentException("Name have sql injection", nameof(Name)); 
            this.Name = Name; 

            this.HashPassword = HashPassword; 
            this.Email = Email; 
        }

        /// <summary> Создание объекта пользователя </summary>
        /// <param name="Login"> Логин пользователя </param>
        /// <param name="Name"> Имя пользователя </param>
        /// <param name="HashPassword"> Хеш пароля </param>
        /// <param name="Email"> Email пользователя </param>
        /// <exception cref="ArgumentException"> Исключение подымаемое если поданые данные не валидны </exception>
        public User( string Login, string Name, string HashPassword, string Email )
            : this(null, Login, Name, HashPassword, Email) {}
    }
}