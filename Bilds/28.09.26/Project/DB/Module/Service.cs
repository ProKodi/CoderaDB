



using Autofac;


namespace DB;


/// <summary>
/// Публичный интерфейс для БД
/// </summary>
public class Service: Module {
    protected override void Load( ContainerBuilder builder ){
        builder.RegisterType<PostgreSQL>()
            .As<IDB>()
            .SingleInstance();
    }
}

