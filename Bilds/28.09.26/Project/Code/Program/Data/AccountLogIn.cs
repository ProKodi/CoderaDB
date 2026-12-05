



using System.ComponentModel.DataAnnotations;



public static partial class Data {
    /// <summary>
    /// Данные для входа в аккаунт
    /// Получаются через HTTP
    /// </summary>
    public record AccountLogIn{
        [Required]
        public string Login { get; set; } = string.Empty;

        [Required]
        public string Password { get; set; } = string.Empty;
    }
}
