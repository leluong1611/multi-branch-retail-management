FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY Retail.Web.csproj ./
RUN dotnet restore Retail.Web.csproj
COPY . ./
RUN dotnet publish Retail.Web.csproj --no-restore -c Release -o /app/publish

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app/publish ./
ENV ASPNETCORE_HTTP_PORTS=8080
EXPOSE 8080
RUN mkdir -p /app/browser-keys && chown "$APP_UID" /app/browser-keys && chmod 0700 /app/browser-keys
USER $APP_UID
ENTRYPOINT ["dotnet", "Retail.Web.dll"]
