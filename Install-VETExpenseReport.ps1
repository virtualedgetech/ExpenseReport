#Requires -Version 7.4
<#
.SYNOPSIS
Provisions SharePoint lists for the Virtual Edge Tech Expense Report solution.

.DESCRIPTION
Uses VET.SharePointProvisioning to validate ExpenseReportLists.csv and
provision its lists, fields, and permissions. Generates temporary seed CSV
files for newly created or recreated lists.
Existing lists are skipped unless Force is specified. This is not a schema
upgrade tool. Power Apps and Power Automate solutions are imported separately.
Ensures the Source Files folder exists in the Shared Documents library.
Excludes the site from search results so that Managers, who have read access
to the site, do not find other employees' expense reports through Microsoft 365
search.

.PARAMETER SharePointSiteUrl
Existing SharePoint Online site used by Expense Report.

.PARAMETER ClientId
Application (client) ID of an Entra registration configured for interactive
PnP authentication.

.PARAMETER OrganizationName
Full organization name shown on expense reports.

.PARAMETER OrganizationShortName
Short organization name shown in the application.

.PARAMETER TimeZone
Windows time zone ID used by the application and flows, such as
Eastern Standard Time or US Mountain Standard Time.

.PARAMETER MileageRate
Reimbursement amount per mile. Enter a nonnegative rate.

.PARAMETER AccessGroupName
SharePoint group receiving the access-group permissions specified in the CSV,
or EveryoneExceptExternalUsers (the default, representing internal tenant users).

.PARAMETER Force
Permanently deletes and recreates existing lists, including data, permissions,
and settings. Recreated lists receive new IDs. Do not use for routine upgrades.

.EXAMPLE
.\Install-VETExpenseReport.ps1 -SharePointSiteUrl 'https://contoso.sharepoint.com/sites/ExpenseReport' -ClientId '00000000-0000-0000-0000-000000000000' -OrganizationName 'Example Organization' -OrganizationShortName 'Example' -TimeZone 'Eastern Standard Time' -MileageRate 0.76 -AccessGroupName 'Expense Report Users'

.NOTES
Requires PowerShell 7.4 or later and VET.SharePointProvisioning with
its PnP.PowerShell dependency. Install the module using the linked documentation.
Keep ExpenseReportLists.csv beside this script.
Completed SharePoint changes are not rolled back if a later operation fails.

.LINK
https://github.com/virtualedgetech/VET.SharePointProvisioning/blob/67450c6b5b9ee50f38a9b0d79214516428a0b42c/README.md
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [uri]$SharePointSiteUrl,

    [Parameter(Mandatory)]
    [guid]$ClientId,

    [Parameter(Mandatory)]
    [ValidateScript({ -not [string]::IsNullOrWhiteSpace($_) })]
    [string]$OrganizationName,

    [Parameter(Mandatory)]
    [ValidateScript({ -not [string]::IsNullOrWhiteSpace($_) })]
    [string]$OrganizationShortName,

    [Parameter(Mandatory)]
    [ValidateSet('Eastern Standard Time', 'Central Standard Time', 'Mountain Standard Time', 'US Mountain Standard Time', 'Pacific Standard Time', 'Alaskan Standard Time', 'Hawaiian Standard Time', 'SA Western Standard Time', 'Atlantic Standard Time', 'UTC')]
    [ValidateNotNullOrEmpty()]
    [string]$TimeZone,

    [Parameter(Mandatory)]
    [ValidateRange('NonNegative')]
    [ValidateScript({ [double]::IsFinite($_) })]
    [double]$MileageRate,

    [ValidateNotNullOrEmpty()]
    [string]$AccessGroupName = 'EveryoneExceptExternalUsers',

    [switch]$Force
)

$ErrorActionPreference = 'Stop'

# Check the application package before importing the module or connecting.
$ListDefinitionPath = Join-Path -Path $PSScriptRoot -ChildPath 'ExpenseReportLists.csv'
if (-not (Test-Path -LiteralPath $ListDefinitionPath -PathType Leaf)) {
    throw "Required Expense Report installation file is missing: $ListDefinitionPath"
}

$TimeZone = $TimeZone.Trim()
try {
    $TimeZone = [TimeZoneInfo]::FindSystemTimeZoneById($TimeZone).Id
}
catch {
    throw "TimeZone must be a valid Windows time zone ID, such as 'Eastern Standard Time'."
}
[string]$IanaTimeZone = ''
if (-not [TimeZoneInfo]::TryConvertWindowsIdToIanaId($TimeZone, [ref]$IanaTimeZone)) {
    throw "Use a Windows time zone ID for Power Automate, such as 'Eastern Standard Time'."
}

try {
    Import-Module VET.SharePointProvisioning -ErrorAction Stop
}
catch {
    throw "Unable to load VET.SharePointProvisioning. Install version 1.1.0 or later using the instructions in INSTALL.md. $($_.Exception.Message)"
}

$TimeZoneAbbreviation = switch ($TimeZone) {
    'Eastern Standard Time' { 'ET' }
    'Central Standard Time' { 'CT' }
    'Mountain Standard Time' { 'MT' }
    'US Mountain Standard Time' { 'MST' }
    'Pacific Standard Time' { 'PT' }
    'Alaskan Standard Time' { 'AKT' }
    'Hawaiian Standard Time' { 'HST' }
    'SA Western Standard Time' { 'AST' }
    'Atlantic Standard Time' { 'AT' }
    'UTC' { 'UTC' }
    default { $TimeZone }
}

$Settings = [ordered]@{
    'Organization Name'             = $OrganizationName.Trim()
    'Organization Short Name'       = $OrganizationShortName.Trim()
    'Time Zone'                     = $TimeZone
    'Time Zone Abbreviation'        = $TimeZoneAbbreviation
    'Mileage Rate'                  = $MileageRate.ToString('R', [Globalization.CultureInfo]::InvariantCulture)
    'Use Entra ID'                  = 'No'
    'Mileage Route PDF Policy'      = 'Optional'
    'Merge Receipts Into Final PDF' = 'No'
    'Disable Self Approval Check'   = 'No'
    'SharePoint Site URL'           = $SharePointSiteUrl.AbsoluteUri.TrimEnd('/')
}

$Categories = @(
    'Mileage', 'Airfare', 'Lodging', 'Meals', 'Parking', 'Taxi/Rideshare',
    'Rental Car', 'Fuel', 'Conference', 'Training', 'Office Supplies',
    'Software', 'Subscription', 'Postage/Shipping', 'Other'
)
$Departments = @(
    'Administration', 'Finance', 'Human Resources', 'Information Technology',
    'Operations', 'Sales and Marketing'
)

# Get the connection
$Connection = Connect-PnPOnline -Url $SharePointSiteUrl -ClientId $ClientId `
    -Interactive -ReturnConnection -ErrorAction Stop

$SettingsFile = 'Expense Report Settings.csv'
$CategoriesFile = 'Expense Categories.csv'
$DepartmentsFile = 'Department Approvers.csv'
$SeedDirectory = [IO.Directory]::CreateTempSubdirectory('ExpenseReport-').FullName
try {
    $Settings.GetEnumerator() | ForEach-Object {
        [pscustomobject]@{ Name = $_.Key; Value = $_.Value }
    } | Export-Csv -LiteralPath (Join-Path $SeedDirectory $SettingsFile)

    $CategoryRows = for ($Index = 0; $Index -lt $Categories.Count; $Index++) {
        [pscustomobject]@{ 'Category Name' = $Categories[$Index]; 'Display Order' = $Index + 1 }
    }
    $CategoryRows | Export-Csv -LiteralPath (Join-Path $SeedDirectory $CategoriesFile)

    $Departments | ForEach-Object {
        [pscustomobject]@{ Title = $_ }
    } | Export-Csv -LiteralPath (Join-Path $SeedDirectory $DepartmentsFile)

    $ProvisioningParameters = @{
        Connection           = $Connection 
        AccessGroupName    = $AccessGroupName
        ListDefinitionPath = $ListDefinitionPath
        ListDataFolderPath = $SeedDirectory
        Force              = $Force
        ErrorAction        = 'Stop'
    }
    VET.SharePointProvisioning\New-VETSharePointApplication @ProvisioningParameters
}
finally {
    foreach ($FileName in $SettingsFile, $CategoriesFile, $DepartmentsFile) {
        [IO.File]::Delete((Join-Path $SeedDirectory $FileName))
    }
    [IO.Directory]::Delete($SeedDirectory)
}

Resolve-PnPFolder -SiteRelativePath 'Shared Documents/Source Files' `
    -Connection $Connection -ErrorAction Stop | Out-Null


Set-PnPWeb -NoCrawl:$true -Connection $Connection -ErrorAction Stop | Out-Null