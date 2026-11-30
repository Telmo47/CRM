# Estágio 1: Build do Worker
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

COPY JobNotificationWorker.csproj ./
RUN dotnet restore JobNotificationWorker.csproj

COPY . .
RUN dotnet publish JobNotificationWorker.csproj -c Release -o /app/publish /p:UseAppHost=false

# Estágio 2: Runtime leve do .NET 
FROM mcr.microsoft.com/dotnet/runtime:10.0 AS final
WORKDIR /app
COPY --from=build /app/publish .

ENTRYPOINT ["dotnet", "JobNotificationWorker.dll"]