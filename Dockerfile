FROM mcr.microsoft.com/dotnet/sdk:10.0.400@sha256:4beef5b8919dcaa2dc924233bd069257e883cc7a061e09088a97d152d6a48510 AS build
WORKDIR /source
COPY global.json Directory.Build.props Directory.Packages.props ./
COPY src/FCG.Users.Api/FCG.Users.Api.csproj src/FCG.Users.Api/packages.lock.json ./src/FCG.Users.Api/
COPY src/FCG.Users.Application/FCG.Users.Application.csproj src/FCG.Users.Application/packages.lock.json ./src/FCG.Users.Application/
COPY src/FCG.Users.Domain/FCG.Users.Domain.csproj src/FCG.Users.Domain/packages.lock.json ./src/FCG.Users.Domain/
COPY src/FCG.Users.Infrastructure/FCG.Users.Infrastructure.csproj src/FCG.Users.Infrastructure/packages.lock.json ./src/FCG.Users.Infrastructure/
RUN dotnet restore src/FCG.Users.Api/FCG.Users.Api.csproj --locked-mode
COPY src/ ./src/
RUN dotnet publish src/FCG.Users.Api/FCG.Users.Api.csproj -c Release --no-restore -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0.11@sha256:011bb5f30180717b1c8b65822ff2c99bcb96bc65af0164589751b83c7b4949f7
WORKDIR /app
COPY --from=build /app/publish ./
ENV ASPNETCORE_HTTP_PORTS=8080
USER app
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=5s --start-period=5s --retries=3 CMD ["dotnet", "FCG.Users.Api.dll", "--healthcheck"]
ENTRYPOINT ["dotnet", "FCG.Users.Api.dll"]
