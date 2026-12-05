



using Microsoft.AspNetCore.Mvc.ModelBinding;


/*
/// Для кастомного парсинга
public interface IFormParsable<T> {
    static abstract T Parse(IFormCollection form);
}

/// <summary>
/// Данный Binder получает форму из HTTP-запроса и вызывает статический метод Parse() соответствующего типа.
/// </summary>
/// <typeparam name="T"> Тип который хотим распарсить </typeparam>
public class FormModelBinder<T>: IModelBinder
    where T : IFormParsable<T>
{
    public async Task BindModelAsync(ModelBindingContext context) {
        try {
            var form = await context.HttpContext.Request.ReadFormAsync(context.HttpContext.RequestAborted);
            var model = T.Parse(form);
            context.Result = ModelBindingResult.Success(model);
        }
        catch (Exception ex) {
            context.ModelState.TryAddModelError( context.ModelName, ex.Message );
            context.Result = ModelBindingResult.Failed();
        }
    }
}


/// <summary>
/// Провайдер будет автоматически находить типы, реализующие IFormParsable<T>, и создавать для них универсальный Binder.
/// </summary>
public class FormModelBinderProvider : IModelBinderProvider {
    public IModelBinder? GetBinder(ModelBinderProviderContext context) {
        var modelType = context.Metadata.ModelType;

        if (context.BindingInfo.BindingSource != BindingSource.Form)  return null;

        if (
            !modelType.GetInterfaces().Any(i =>
                i.IsGenericType && (i.GetGenericTypeDefinition() == typeof(IFormParsable<>)) &&
                i.GenericTypeArguments[0] == modelType
            )
        ) return null;

        var binderType = typeof(FormModelBinder<>).MakeGenericType(modelType);
        return (IModelBinder)Activator.CreateInstance(binderType)!;
    }
}

public class RegisterRequest : IFormParsable<RegisterRequest>
{
    public string Login { get; set; } = "";
    public string Username { get; set; } = "";
    public string Password { get; set; } = "";
    public string Email { get; set; } = "";

    public static RegisterRequest Parse(IFormCollection form)
    {
        return new RegisterRequest
        {
            Login = form["Login"].ToString(),
            Username = form["Username"].ToString(),
            Password = form["Password"].ToString(),
            Email = form["Email"].ToString()
        };
    }
}


// DTO авторизации
public class LoginRequest : IFormParsable<RegisterRequest>
{
    [Required]
    public string Login { get; set; } = string.Empty;

    [Required]
    public string Password { get; set; } = string.Empty;


    public static RegisterRequest Parse(IFormCollection form)
    {
        return new RegisterRequest
        {
            Login = form["Login"].ToString(),
            Password = form["Password"].ToString(),
        };
    }
}
*/