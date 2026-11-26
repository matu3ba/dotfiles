FROM mcr.microsoft.com/dotnet/sdk:10.0-alpine AS build
WORKDIR /app
COPY . ./
RUN dotnet restore -p:TreatWarningsAsErrors=true
RUN dotnet format . --verify-no-changes
RUN dotnet publish -o out -p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0-alpine
WORKDIR /app
COPY --from=build /app/out .
ENTRYPOINT ["dotnet", "ApiConfKc.dll"]
