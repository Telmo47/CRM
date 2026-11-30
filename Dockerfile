# Estágio 1: Build da aplicação
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copiar csproj e restaurar dependências 
COPY CRM.csproj ./
RUN dotnet restore CRM.csproj

# Copiar todo o código e compilar em modo Release
COPY . .
RUN dotnet publish CRM.csproj -c Release -o /app/publish /p:UseAppHost=false

# Estágio 2: Runtime leve do ASP.NET Core
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
COPY --from=build /app/publish .

EXPOSE 8080
ENTRYPOINT ["dotnet", "CRM.dll"]