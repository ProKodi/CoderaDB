



#define TestingGUI


using Microsoft.AspNetCore.Mvc;


#if TestingGUI

[ApiController]
[Route("account")]
public class GUIController : ControllerBase {
    /// <summary> Страница регистрации </summary>
    [HttpGet("register")]
    public IActionResult Register()
    {
        string html = """
        <!DOCTYPE html>
        <html lang="ru">
        <head>
            <meta charset="UTF-8">
            <title>Регистрация</title>
        </head>
        <body>
            <h1>Регистрация</h1>

            <form method="POST" action="/api/account/register">
                <label>Логин</label>
                <input type="text" name="Login" required>

                <label>Имя пользователя</label>
                <input type="text" name="Name" required>

                <label>Почта</label>
                <input type="email" name="Email" required>

                <label>Пароль</label>
                <input type="password" name="Password" required>

                <button type="submit">Зарегистрироваться</button>
            </form>

            <a href="/account/login">Войти</a>
            <a href="/api/account/logout">Выйти</a>
        </body>
        </html>
        """;

        return Content(html, "text/html");
    }

    /// <summary> Страница авторизации </summary>
    [HttpGet("login")]
    public IActionResult Login()
    {
        string html = """
        <!DOCTYPE html>
        <html lang="ru">
        <head>
            <meta charset="UTF-8">
            <title>Авторизация</title>
        </head>
        <body>
            <h1>Авторизация</h1>

            <form method="POST" action="/api/account/login">
                <label>Логин или почта</label>
                <input type="text" name="Login" required>

                <label>Пароль</label>
                <input type="password" name="Password" required>

                <button type="submit">Войти</button>
            </form>

            <a href="/account/register">Регистрация</a>
            <a href="/api/account/logout">Выйти</a>
        </body>
        </html>
        """;

        return Content(html, "text/html");
    }
}

#else

#endif