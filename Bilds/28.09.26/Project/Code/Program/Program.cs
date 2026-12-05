



using Microsoft.AspNetCore.Authentication.Cookies;


public static class Program{
    public static async Task Main(string[] args) {
        try{
            var builder = WebApplication.CreateBuilder(args);

            Const.Initialization(builder.Configuration); 

            builder.Services.AddControllers(/*options =>
            {
                options.ModelBinderProviders.Insert(
                    0,
                    new FormModelBinderProvider()
                );
            }*/);

            // Регистрируем Cookie-аутентификацию
            builder.Services
                .AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
                .AddCookie(options => {
                    options.Cookie.Name = "auth";
                    options.LoginPath = "/account/login"; 

                    // Если пользователь вошел, но не имеет прав, возвращаем код 403 (Forbidden)
                    options.Events.OnRedirectToAccessDenied = context => {
                        context.Response.StatusCode = StatusCodes.Status403Forbidden;
                        return Task.CompletedTask;
                    };

                    options.ExpireTimeSpan = TimeSpan.FromHours(8);
                    options.SlidingExpiration = true;
                });

            // Добавляем поддержку атрибута [Authorize]
            builder.Services.AddAuthorization();          
            
            var app = builder.Build();


            app.UseAuthentication();
            app.UseAuthorization();

            app.MapControllers();
            app.MapGet("/", () => "Hello World!");

            await app.RunAsync();
        }
        finally { }

        Const.Finalisation(); 
    }
}
