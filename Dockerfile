FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY src/UserOrgManagement.Api/UserOrgManagement.Api.csproj src/UserOrgManagement.Api/
RUN dotnet restore src/UserOrgManagement.Api/UserOrgManagement.Api.csproj
COPY src/ src/
RUN dotnet publish src/UserOrgManagement.Api/UserOrgManagement.Api.csproj -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app
COPY --from=build /app .
RUN mkdir -p /data
ENV ASPNETCORE_URLS=http://+:8080
ENV ConnectionStrings__Default="Data Source=/data/app.db"
VOLUME /data
EXPOSE 8080
ENTRYPOINT ["dotnet", "UserOrgManagement.Api.dll"]
