



dotnet new sln -n Project



:: Для Code
mkdir Code
cd Code
dotnet new web
dotnet add package Autofac
cd ..

dotnet sln add Code/Code.csproj



:: Для Test
mkdir Test
cd Test
dotnet new xunit
dotnet add reference ../Code/Code.csproj
cd ..
dotnet sln add Test/Test.csproj


:: Для Data
dotnet new classlib -n Data
dotnet sln add Data/Data.csproj
cd Code
dotnet add reference ../Data/Data.csproj
cd ../Test
dotnet add reference ../Data/Data.csproj

cd ../Data

:: dotnet remove package OpenCvSharp4
:: dotnet remove package OpenCvSharp4.runtime.win
dotnet add package OpenCvSharp4
dotnet add package OpenCvSharp4.runtime.win