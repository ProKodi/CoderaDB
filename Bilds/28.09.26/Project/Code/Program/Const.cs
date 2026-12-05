



using Autofac;


public static class Const{
    /// <summary> DI контейнер </summary>
    public static IContainer DiCont{ get; private set; } = null!;

    /// <summary> База даных </summary>
    public static DB.IDB DB{ get; private set; } = null!; 


    /// <summary> Метод инициализации констант </summary>
    public static void Initialization(IConfiguration conf) {
        ContainerBuilder builder = new ContainerBuilder();

        builder.__DB(conf.GetSection("Database"));

        DiCont = builder.Build();

        /// Добавление ссылок
        DB = DiCont.Resolve<DB.IDB>();
    }


    /// <summary> Метод регистрации БД в DI контейнере </summary>
    /// <param name="builder"> Строитель DI контейнера </param>
    /// <param name="conf"> Конфиг БД </param>
    /// <exception cref="InvalidOperationException"> Исключение подымаемое если конф не корректен </exception>
    private static void __DB(this ContainerBuilder builder, IConfigurationSection conf){
        if(!conf.Exists()) 
            throw new InvalidOperationException("Database configuration not found");

        string? Host = conf.GetValue<string>("Host");
        int? Port = conf.GetValue<int>("Port");
        string? Database = conf.GetValue<string>("Database");
        string? Username = conf.GetValue<string>("Username");
        string? Password = conf.GetValue<string>("Password");

        if( 
            (Host == null) || (Port == null) || (Database == null) || 
            (Username == null) || (Password == null) 
        )
            throw new InvalidOperationException("Database configuration not found");

        builder.RegisterInstance( new DB.Config(Host, Port.Value, Database, Username, Password) )
            .As<DB.Config>()
            .SingleInstance();

        // Регистрация сервисов
        builder.RegisterModule<DB.Service>();
    }


    /// <summary> Метод уничтожения констант </summary>
    public static void Finalisation(){ DiCont.Dispose(); }
}
