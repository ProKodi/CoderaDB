



using System.Text.RegularExpressions;


namespace DB;


/// <summary> Стат класс для функций работающих с данными в/из БД </summary>
public static partial class Functions{
    /// <summary> Возможные паттеры иньекций </summary>
    private static readonly Regex[] __SqlInjPattern = [
        new Regex(@"(( ?drop ).*( ?table )|( ?database ))", RegexOptions.IgnoreCase), 
        new Regex(@"(( ?update ).*( ?set ))", RegexOptions.IgnoreCase), 
        new Regex(@"(( ?insert ).*( ?into ))", RegexOptions.IgnoreCase), 
        new Regex(@"(( ?delete ).*( ?from ))", RegexOptions.IgnoreCase), 
        new Regex(@"(( ?select ).*( from ))", RegexOptions.IgnoreCase), 
        new Regex(@"((--)|(=)|(;)|(/))", RegexOptions.IgnoreCase), 
        new Regex(@"(( or )|( and ))", RegexOptions.IgnoreCase), 
    ];


    /// <summary> Проверка строки на SQL иньекцию </summary>
    /// <param name="text"> Текст для проверки </param>
    /// <returns> true - обнаружена иньекция, false - иньекции нет </returns>
    public static bool CheckSqlInjection(string text){
        bool flag = false; 
        Parallel.ForEach( __SqlInjPattern, (pattern, pls) => { 
            if(pattern.IsMatch(text)){
                flag = true; 
                pls.Stop();
            }
        });
        return flag; 
    }
}