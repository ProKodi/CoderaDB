



dotnet new sln -n Project



:: Для Code
mkdir Code
cd Code
dotnet new webapi 
cd ..

dotnet sln add Code/Code.csproj



:: Для EmailService
dotnet new classlib -n EmailService
dotnet sln add EmailService/EmailService.csproj
cd Code
dotnet add reference ../EmailService/EmailService.csproj

cd ../EmailService

:: dotnet remove package MailKit
dotnet add package MailKit
:: dotnet remove package Microsoft.Extensions.Options.ConfigurationExtensions
dotnet add package Microsoft.Extensions.Options.ConfigurationExtensions
:: dotnet remove package Microsoft.Extensions.DependencyInjection.Abstractions
dotnet add package Microsoft.Extensions.DependencyInjection.Abstractions

cd ..