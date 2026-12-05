



using System.Security.Claims;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;


[ApiController]
[Route("api/account")]
public class AccountController : ControllerBase {
    /// <summary> Метод создающий принципал </summary>
    /// <param name="user"> Объект пользователя </param>
    private async Task __CreatePrincipal(DB.Data.User user) {
        // Эти данные будут сохранены внутри зашифрованной cookie.
        var claims = new List<Claim> { 
            new Claim(ClaimTypes.Name, user.Name),
            new Claim(ClaimTypes.NameIdentifier, user.Login),
            new Claim(ClaimTypes.Email, user.Email),
        };

        // Создаём принципал.
        var principal = new ClaimsPrincipal( new ClaimsIdentity(
            claims, CookieAuthenticationDefaults.AuthenticationScheme
        ));

        await HttpContext.SignInAsync(
            CookieAuthenticationDefaults.AuthenticationScheme, principal
        );
    }


    // Обработка регистрации
    [HttpPost("register")]
    public async Task<IActionResult> Register([FromForm] Data.AccountReg reg_acc) {
        DB.Data.User user;
        Task<bool> task_ifExistLogin;

        try{ task_ifExistLogin = Const.DB.ExistLogin(reg_acc.Login); }
        catch (ArgumentException){ return Problem( detail: "Введеный логин не корректен"); }
        catch { return Problem( detail: "Не удалось проверить существование логина"); }

        try{ 
            Task<DB.Data.User?> task_Convert = reg_acc.ToDB();

            if (await task_ifExistLogin){ return Problem( detail: "Данный логин уже занят" ); }
            DB.Data.User? temp = await task_Convert; 

            if(temp == null) return Problem( detail: "Введены не корректные данные");
            
            user = (DB.Data.User)temp; 

            await Const.DB.CreateUser(user); 
        }
        catch{ return Problem( detail: "Не удалось зарегестрировать пользователя"); }

        await this.__CreatePrincipal(user); 

        return Ok(new { Message = "Пользователь зарегестрирован" });
    }


    // Обработка авторизации
    [HttpPost("login")]
    public async Task<IActionResult> Login([FromForm] Data.AccountLogIn request){
        DB.Data.User user;

        try {
            DB.Data.User? temp = await Const.DB.GetUser(request.Login); 
            if(temp == null) return Problem( detail: "Не удалось найти пользователя");
            user = (DB.Data.User)temp; 
        }
        catch{ return Problem( detail: "Не удалось найти пользователя"); }

        if(!await DB.Functions.Hash(request.Password, user.HashPassword))
            return Problem( detail: "Введен не верный логин/пароль");

        await this.__CreatePrincipal(user); 

        return Ok(new { Message = "Пользователь авторизирован" });
    }


    // Обработка выхода
    [HttpGet("logout")]
    public async Task<IActionResult> Logout(){
        // Удаляем cookie аутентификации
        await HttpContext.SignOutAsync( CookieAuthenticationDefaults.AuthenticationScheme );

        return Ok(new { Message = "Пользователь вышел с системы" });
    }
}

