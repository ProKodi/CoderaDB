



dotnet new sln -n Project



:: Для Code
mkdir Code
cd Code
dotnet new web
cd ..

dotnet sln add Code/Code.csproj



:: :: Для Test
:: mkdir Test
:: cd Test
:: dotnet new xunit
:: dotnet add reference ../Code/Code.csproj
:: cd ..
:: dotnet sln add Test/Test.csproj


:: Для DB
dotnet new classlib -n DB
dotnet sln add DB/DB.csproj
cd Code
dotnet add reference ../DB/DB.csproj
:: cd ../Test
:: dotnet add reference ../DB/DB.csproj

cd ../DB

:: dotnet remove package Npgsql
dotnet add package Npgsql 
:: dotnet remove package Autofac
dotnet add package Autofac
:: dotnet remove package Konscious.Security.Cryptography.Argon2
dotnet add package Konscious.Security.Cryptography.Argon2

cd ..