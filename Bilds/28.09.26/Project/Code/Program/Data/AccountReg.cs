



using System.ComponentModel.DataAnnotations;


public static partial class Data {
    /// <summary>
    /// Данные аккаунта для регистрации. 
    /// Получаются через HTTP
    /// </summary>
    public record AccountReg{
        [Required]
        public string Login { get; set; } = "";
        [Required]
        public string Name { get; set; } = "";
        [Required]
        public string Password { get; set; } = "";
        [Required]
        public string Email { get; set; } = "";

        /// <summary> Конвертирует данные из HTTP в формат понятный БД </summary>
        /// <returns> Данные пользователя в понятной для БД форме </returns>
        public async Task<DB.Data.User?> ToDB(){
            try{
                return new DB.Data.User(
                    Login, Name, await DB.Functions.Hash(Password), Email
                ); 
            }
            catch(ArgumentException){ return null; }
        }
    }
}