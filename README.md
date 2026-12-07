# Xperience Community: Exports

## Description

This package adds CSV exports to selected Xperience by Kentico administration listings. Developers can also extend the implementation to support additional listing pages.

![Xperience by Kentico Exports](https://raw.githubusercontent.com/benquinlan-07/xperience-community-exports/refs/heads/main/images/export-users.png)

## Library Version Matrix

| Xperience Version | Library Version |
| ----------------- | --------------- |
| `>= 30.8.0, < 31.11.0` | `1.0.0` |
| `>= 31.11.0` | `1.1.0` |

## Dependencies

- [ASP.NET Core 8.0](https://dotnet.microsoft.com/en-us/download)
- [Xperience by Kentico](https://docs.kentico.com)

## Package Installation

Add the package to your application using the .NET CLI:

```powershell
dotnet add package XperienceCommunity.Exports
```

Or use the Package Manager Console:

```powershell
Install-Package XperienceCommunity.Exports
```

## Quick Start

1. Install the NuGet package.
1. Grant the relevant export permission to the required roles in the **Role management** application.
1. Log in to the administration and open one of the supported listings:

    - Users
    - Members
    - Orders
    - Customers
    - Forms

Xperience by Kentico 31.11.0 and later provide the **Form Submissions** export natively, including column selection, workspace permission checks and a 50,000-row limit. The package therefore only adds the export to the **Forms** listing on that version; it does not add a second submissions export.

## Permissions

For the Forms application on Xperience 31.11.0 and later, grant the workspace-level **Export** permission for each workspace whose forms should be exportable. The package scopes the exported data and permission evaluation to the active workspace.

Other supported applications use the `XperienceCommunity_Exports_Export` application permission added by the corresponding page extender.

## Adding Export to Listing Pages

Create a class derived from `XperienceCommunity.Exports.PageExtenders.Base.ExportPageExtender<TPage>` and implement the required members. Register the page extender with an assembly attribute:

```csharp
[assembly: PageExtender(typeof(UserListPageExtender))]
```

## Transformers

Implement `XperienceCommunity.Exports.Transformers.IExportDataTransformer` to transform data exported through a package-owned page extender, then register the implementation with dependency injection.

Transformers do not modify Xperience's native Form Submissions export. To customise native submission values, use the platform's form component text-extractor extension point.

## End-to-End Testing

The repository includes scripts for provisioning a Dancing Goat sample site and running the Selenium suite:

```powershell
Set-Location .\example
.\Init-DancingGoat.ps1
Set-Location ".\DancingGoat\31.11.0"
.\Run-UITests.ps1
```

The provisioning script expects:

- A running local SQL Server instance (`localhost` by default).
- An Xperience licence at `C:\Temp\xbyk-license.txt`.
- The required Xperience .NET and Node.js tooling.

The UI suite covers the site, admin access, Users, Members, Forms, Customers, Orders and the native Form Submissions export.
