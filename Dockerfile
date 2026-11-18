# Pla-ra's server: docker build -t plara . && docker run -p 9100:9100 -v plara-data:/app/data plara
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY global.json Directory.Build.props ./
COPY src/Somtum.Plara/Somtum.Plara.csproj src/Somtum.Plara/
COPY src/Somtum.Plara.Server/Somtum.Plara.Server.csproj src/Somtum.Plara.Server/
RUN dotnet restore src/Somtum.Plara.Server/Somtum.Plara.Server.csproj
COPY src/ src/
RUN dotnet publish src/Somtum.Plara.Server/Somtum.Plara.Server.csproj -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app ./
# Pinned ruleset DLLs and the .osu cache.
RUN mkdir -p /app/data && chown "$APP_UID" /app/data
USER $APP_UID
ENV PLARA_RULESET_DIR=/app/data/rulesets \
    OSU_CACHE_DIR=/app/data/osu
EXPOSE 9100
ENTRYPOINT ["dotnet", "Somtum.Plara.Server.dll"]
