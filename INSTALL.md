# Expense Report Installation

This document describes how to install the **Expense Report** Microsoft Power
Platform solution from **Virtual Edge Technologies LLC**
([Virtual Edge Tech](https://virtualedgetech.com/)).

The installation process provisions the required SharePoint Online components,
imports the Expense Report Power Platform solutions, and prepares the
application for organization-specific configuration through the
**Expense Report Administration** application.

## Installation Overview

Installation consists of the following major activities:

- Gather the solution export and SharePoint installer files.
- Review the prerequisites.
- Prepare the SharePoint Online site.
- Install or load the required PowerShell modules.
- Register or identify a Microsoft Entra application for PnP.PowerShell.
- Run `Install-VETExpenseReport.ps1`.
- Import the **ExpenseReport** solution into the test environment.
- Configure the required Power Platform connections and environment variables.
- Configure Expense Report through the **Expense Report Administration**
  application.
- Install the recommended PDF Merge add-on.
- Share the applications with test users and configure their SharePoint and
  run-only access.
- Validate the installation.
- Roll out access to the intended users.

## Gather the Installation Files

Download the files from the **Assets** section of the
[latest release](../../releases/latest) on the GitHub Releases page. The
solution ZIPs are not stored in the repository files.

- `ExpenseReport_<version>_managed.zip`: the managed base solution.
  **Recommended.**
- `ExpenseReportPDFMergeFeature_<version>_managed.zip`: the managed receipt
  merge add-on. Recommended.
- `ExpenseReport_<version>.zip` and `ExpenseReportPDFMergeFeature_<version>.zip`:
  the unmanaged versions of the same solutions, for organizations that will
  change the apps or flows.
- **Source code (zip)**: contains the SharePoint installer files
  `Install-VETExpenseReport.ps1` and `ExpenseReportLists.csv`.

Extract the source code ZIP and keep the two installer files in the same
folder. Do not extract the solution ZIPs; import them intact.

### Choose Managed or Unmanaged

**Use the managed solutions unless you need to change the apps or flows.**
They make Expense Report simpler to fix and update.

| | Managed (recommended) | Unmanaged |
| --- | --- | --- |
| Best for | Using Expense Report as supplied | Changing the apps or flows |
| Updating | Import the new release over the current one | High risk that the update fails |
| Your changes | Settings are kept. Do not edit the apps or flows. | Must be recreated by hand after an update |
| Uninstalling | Deleting the solution removes the apps and flows | Each app and flow must be deleted by hand |

> **Warning:** If you use the unmanaged solutions, there is a high risk that
> updating Expense Report will fail. You will then have to delete every app and
> flow that was changed before importing the new release, and recreate your
> changes to the Power Apps applications and Power Automate flows by hand.

You can still select connections, set environment variables, share the apps,
and use every setting in the **Expense Report Administration** application with
the managed solutions.

Use the same type for the base solution and the add-on. A managed solution
cannot be imported into an environment that contains its unmanaged version. See
[Switch from Unmanaged to Managed](#switch-from-unmanaged-to-managed).

## Prerequisites

Before beginning the installation, verify that you have:

- A Microsoft 365 tenant
- Access to Microsoft Power Apps
- Access to Microsoft Power Automate
- A target Power Platform environment with a Microsoft Dataverse database
- SharePoint Online
- Permission to create or configure the SharePoint site used by Expense Report
- Permission to import Power Platform solutions
- Permission to configure Power Platform connections and environment variables
- PowerShell 7.4 or later (and any higher requirement of the selected PnP.PowerShell version)
- VET.SharePointProvisioning **1.1.0 or later** and its compatible PnP.PowerShell
  dependency. Installation was tested with PnP.PowerShell 3.5.0.
- OneDrive for Business provisioned for each Expense Report user. See
  [OneDrive for Business](#onedrive-for-business).
- A Microsoft Entra application registration that can be used by
  PnP.PowerShell for interactive authentication

Microsoft Entra ID integration within Expense Report is optional. However, a
Microsoft Entra application registration is required by the installation
process for PnP.PowerShell authentication.

### Set Up the Expense Report Service Account

Run `Install-VETExpenseReport.ps1` with an existing administrator account that
can provision lists and manage permissions on the target Expense Report site.
Use that account at the interactive sign-in prompt.

Create or designate a dedicated, organization-managed Microsoft 365 user account
for Expense Report. This service account owns the shared Power Automate
connections used by automated and child flows after installation.

- Assign the licenses needed for the services the account uses. If you install
  PDF Merge, see the [add-on licensing requirement](#before-you-begin).
- Grant the account the SharePoint access the flows need, including read access
  to settings, read and write access to submission and authoritative records,
  and permission to manage files in Shared Documents.
- Sign in to OneDrive for Business as the service account to provision its
  OneDrive before testing PDF generation.

## Step 1: Prepare the SharePoint Site

Create or select the SharePoint Online site that will host Expense Report.

Example:

```text
https://contoso.sharepoint.com/sites/ExpenseReport
```

A dedicated SharePoint site is recommended so that Expense Report data,
configuration, and administrative access can be managed independently from
unrelated SharePoint content.

If you create the site with PnP.PowerShell and it reports "Attempted to perform
an unauthorized operation," see
[Known Installation Issues](#known-installation-issues).

## Step 2: Install the Provisioning Module

Use the shared [module installation instructions](https://github.com/virtualedgetech/VET.SharePointProvisioning/blob/67450c6b5b9ee50f38a9b0d79214516428a0b42c/README.md#install-from-powershell-gallery)
or [source installation instructions](https://github.com/virtualedgetech/VET.SharePointProvisioning/blob/67450c6b5b9ee50f38a9b0d79214516428a0b42c/README.md#install-from-source).
The Expense Report installer requires **VET.SharePointProvisioning 1.1.0 or
later**, because it passes its own PnP.PowerShell connection to the module.
If an older version is installed, run `Update-Module VET.SharePointProvisioning`.
PnP.PowerShell is the module's dependency.

See the shared [requirements](https://github.com/virtualedgetech/VET.SharePointProvisioning/blob/67450c6b5b9ee50f38a9b0d79214516428a0b42c/README.md#requirements) for the provisioning
environment. The module is installed separately and need not be copied into
the Expense Report installation folder.

These links identify the documentation revision reviewed for this installer.

## Step 3: Prepare Microsoft Entra Authentication

Follow the shared [interactive sign-in registration instructions](https://github.com/virtualedgetech/VET.SharePointProvisioning/blob/67450c6b5b9ee50f38a9b0d79214516428a0b42c/README.md#app-registration-for-interactive-sign-in)
or reuse a suitable registration. Have its **Application (client) ID** ready
for the Expense Report installer's `ClientId` parameter.

The provisioning registration is separate from the application's optional
Entra ID integration. The signed-in administrator must have permission to
provision lists and manage permissions on the target site.

## Step 4: Run the SharePoint Installer

Open PowerShell and change to the directory containing the extracted Expense
Report installation files.

Example:

```powershell
Set-Location "C:\ExpenseReport"
```

Run the installer with the site URL, Entra application (client) ID, organization
names, Windows time zone ID, and approved mileage reimbursement rate.

Example:

```powershell
.\Install-VETExpenseReport.ps1 `
    -SharePointSiteUrl "https://contoso.sharepoint.com/sites/ExpenseReport" `
    -ClientId "00000000-0000-0000-0000-000000000000" `
    -OrganizationName "Example Organization" `
    -OrganizationShortName "Example" `
    -TimeZone "Eastern Standard Time" `
    -MileageRate 0.76
```

The script checks required files and the module validates the list definition
before opening an interactive Microsoft authentication window. To restrict
access-group grants, add `-AccessGroupName "Expense Report Users"` and use an
existing SharePoint group.

Sign in with the administrator account identified for SharePoint provisioning
under [Prerequisites](#prerequisites).

The installer also creates the `Shared Documents/Source Files` folder and
excludes the site from search results, so expense reports do not appear in
Microsoft 365 search. To confirm, open **Site settings** > **Search and offline
availability** and check that **Allow this site to appear in search results**
is set to **No**.

### Installer Parameter Reference

| Parameter | Required | Description |
| --- | --- | --- |
| `SharePointSiteUrl` | Yes | SharePoint Online site where Expense Report components will be provisioned. |
| `ClientId` | Yes | Microsoft Entra Application client ID used by PnP.PowerShell authentication. |
| `OrganizationName` | Yes | Full organization name shown on reports. |
| `OrganizationShortName` | Yes | Short organization name shown in the app. |
| `TimeZone` | Yes | Windows time zone ID, such as `Eastern Standard Time`. |
| `MileageRate` | Yes | Approved reimbursement amount per mile. |
| `AccessGroupName` | No | SharePoint group receiving the CSV-defined access-group permissions. Defaults to `EveryoneExceptExternalUsers` (internal tenant users). |
| `Force` | No | Recreates existing Expense Report SharePoint components. Use only when existing data can be removed. |

The `-Force` parameter should normally be used only during initial deployment,
testing, development, or application-reset scenarios.

> **Warning:** Do not use `-Force` on a production Expense Report installation
> unless the existing application data is intentionally being removed.
> Recreated lists receive new IDs; application references may need reconfiguration.

See the module's [existing-list and destructive-operation behavior](https://github.com/virtualedgetech/VET.SharePointProvisioning/blob/67450c6b5b9ee50f38a9b0d79214516428a0b42c/README.md#existing-lists-and-destructive-operations).

### Initial Configuration Files

Keep `ExpenseReportLists.csv` beside the installer. The installer generates
`Expense Report Settings.csv`, `Expense Categories.csv`, and
`Department Approvers.csv` in a temporary folder and removes them after
provisioning. It uses the site URL passed to the installer for the archive link
and includes generic categories and sample departments.

`New-VETSharePointApplication` loads the seed data only for newly created or
recreated lists. See the shared
[seed-data rules](https://github.com/virtualedgetech/VET.SharePointProvisioning/blob/67450c6b5b9ee50f38a9b0d79214516428a0b42c/README.md#seed-data).

Receipt routing starts as Optional, PDF merging starts disabled, and
self-approval protection starts enabled. Replace sample departments as needed.
Configure and enable Department and Finance Approvers before testing.

## Step 5: Import the Power Platform Solution

Import the base solution you chose under
[Choose Managed or Unmanaged](#choose-managed-or-unmanaged) into the target
Power Platform environment. `ExpenseReport_<version>_managed.zip` is recommended.
The base solution contains both canvas apps and 12 flows, including standard PDF
generation. See [FLOWS.md](FLOWS.md) for the inventory.

## Step 6: Configure Connections and Environment Variables

During solution import, Power Platform prompts for the connections and
environment-specific SharePoint resources used by the solution.

Create the shared connections in the target Power Platform environment while
signed in as the [Expense Report service account](#set-up-the-expense-report-service-account).
During import, select those connections for the connection references used by
the automated and child flows. The two flows called directly by the employee app
use [connections provided by the run-only user](#grant-run-only-access-to-the-application-flows)
when they run.

Select the Expense Report SharePoint site and the corresponding SharePoint
lists created by the installer. The import interface identifies each
environment variable and describes the resource it requires.

Verify that all imported Power Automate flows use the appropriate connections
for the target environment. Set **Expense Report Submission Queue List** to the
queue created by the installer. The employee app uses this environment
variable. **ERMAIN - Process Expense Report Submissions** uses the configured
SharePoint site and the list title **Expense Report Submission Queue**. Keep
that title and verify during installation testing that a test submission
creates a queue item and starts the flow. The queue's **Expense Report
Submission ID** field has the internal name `ExpenseReportSubmissionID`.

### Verify Imported Flows

After importing the **ExpenseReport** solution, confirm that all Expense
Report flows are enabled and started successfully.

If the solution import reports warnings related to connections or connection
references, review the affected flows before continuing. A flow may import
successfully but remain disabled or fail to start until its connection issue is
resolved.

Before validating the application:

- Confirm that all Expense Report flows are enabled.
- Verify that required connections and connection references are valid.
- Resolve connection-related warnings reported during import.
- Confirm that affected flows can be opened without configuration errors.

### PDF Merge Add-on (Recommended)

The base solution archives each report PDF and its receipts as separate files in
`Shared Documents/Source Files`. The PDF Merge add-on combines them into one
PDF per approved report, `<report number>.pdf` in Shared Documents. That single
file is a complete, self-contained record of the report and is easy to find
and to copy to a long-term archive. Installing it is recommended. See
[Step 7A](#step-7a-install-the-pdf-merge-add-on-recommended).

### OneDrive for Business

Three flows create a temporary HTML file in a `Temp` folder in OneDrive for
Business, convert it to PDF, and then delete it:

- **ERCHILD - Generate Expense Report PDF** uses the Expense Report service
  account's OneDrive connection configured at import.
- **ERAPP - Generate Employee Certification PDF** and **ERAPP - Generate
  Expense Attachment PDF From Photo** run with each user's own OneDrive
  connection. Every Expense Report user needs a licensed, provisioned OneDrive
  for Business.

If a run fails before its delete step, a temporary file can remain in that
`Temp` folder. It is safe to delete.

## Step 7: Configure Expense Report

Open the **Expense Report Administration** application and complete the
required organization-specific configuration.

At minimum, review the Settings, Expense Categories, Department Approvers, and
Finance Approvers areas.

All supported Expense Report configuration is performed through the
**Expense Report Administration** application.

See [ADMINISTRATION.md](ADMINISTRATION.md) for configuration and administration
guidance.

## Step 7A: Install the PDF Merge Add-on (Recommended)

Complete Steps 5 through 7 first. The add-on uses the same SharePoint site and
environment variable as the base solution.

### Before You Begin

- **Power Automate Premium.** The add-on uses the Adobe PDF Services connector,
  which is a premium connector. The account that owns the add-on's connections
  needs a Power Automate Premium license (or another license that includes
  premium connectors). Use the Expense Report service account.
- **Adobe PDF Services credentials.** A Client ID and Client Secret from
  Adobe. See [Set Up Adobe PDF Services](#set-up-adobe-pdf-services) below.

### Set Up Adobe PDF Services

Adobe PDF Services has a free tier. Adobe's
[pricing page](https://developer.adobe.com/document-services/pricing/main)
describes it as 500 Document Transactions per month, with no credit card
required. Check that page for current terms, and confirm with Adobe that the
free tier fits production use in your organization.

**How many reports the free tier covers.** The add-on makes one Combine PDF
call for each approved report when merging is on. Adobe counts Combine as one
Document Transaction for each 50 pages of the merged PDF
([Licensing and Usage Limits](https://developer.adobe.com/document-services/docs/overview/limits)).
A typical report with a few one-page receipts uses one transaction, so the free
tier covers about 500 approved reports a month. A merged PDF of 51 to 100 pages
uses two. If the U.S. region fails and the flow retries in Europe, that report
may use one more transaction.

**Create the credentials:**

1. Sign up or sign in through Adobe's
   [Power Automate getting started page](https://www.adobe.com/go/getstarted_powerautomate).
   Use an Adobe account that your organization owns, such as one tied to a
   shared mailbox, not a staff member's personal account.
2. In the [Adobe Developer Console](https://developer.adobe.com/console),
   create a project and add the **PDF Services API** with **OAuth
   Server-to-Server** credentials. Adobe's
   [Getting Credentials](https://developer.adobe.com/document-services/docs/overview/pdf-services-api/gettingstarted/)
   page has the current steps.
3. Copy the **Client ID** and **Client Secret**. Store the secret in your
   organization's password manager. You enter both once, when you create the
   connection during import.

**The Power Automate connection.** When you create the Adobe PDF Services
connection, choose the **Oauth Server-to-Server Credentials** authentication
type. It asks only for the Client ID and Client Secret. The other types are
deprecated. The connector is premium in Power Automate, so the free Adobe tier
does not remove the Power Automate Premium requirement above. See Microsoft's
[Adobe PDF Services connector reference](https://learn.microsoft.com/connectors/adobepdftools/).

**When the monthly limit runs out.** Adobe rejects further Combine requests
until the next month. The add-on records a **PDF Merge Retry** warning, tries
Europe, then records a **PDF Merge Failed** error, and the run ends as Failed.
The standard report PDF from the base solution is not affected; only the merged
copy is missing. To raise the limit, contact Adobe sales from the pricing page.
If Adobe issues new credentials, edit the Adobe PDF Services connection in
Power Automate under **Connections** and enter the new Client ID and Client
Secret. To create a merged PDF for a report that failed, resubmit its failed
run from the flow's run history.

### Import the Add-on

1. In Power Apps, select the same environment as the base solution, then
   select **Solutions** > **Import solution**.
2. Browse to `ExpenseReportPDFMergeFeature_<version>_managed.zip` and select
   **Next**. If you installed the unmanaged base solution, use the unmanaged
   add-on, `ExpenseReportPDFMergeFeature_<version>.zip`.
3. On the **Connections** page:
   - For **Expense Report - SharePoint**, select the same SharePoint connection
     used by the base solution.
   - For **Expense Report - AdobePDFServices**, select **New connection**,
     enter the Adobe **Client ID** and **Client Secret**, and create the
     connection. Return to the import and select it.
4. On the **Environment variables** page, **Expense Report Site** should already
   show the site set for the base solution. If it is blank, select the same
   Expense Report site.
5. Select **Import** and wait for the import to finish.

### Turn On the Merge Flow

1. Open the **Expense Report PDF Merge Feature** solution and select
   **ERMAIN - Merge Receipts for Approved Expense Reports**.
2. If the flow is off, select **Turn on**. Confirm that it shows no connection
   errors.

### Enable Merging in Expense Report

1. Open the **Expense Report Administration** app and select **Settings**.
2. Set **Merge Receipts into Final PDF** to **Yes** and save.

From then on, each report that Finance approves gets a
`<report number>.approved` marker file in Shared Documents. The marker starts
the merge flow, which writes `<report number>.pdf` to Shared Documents. Rejected
reports, and reports approved while the setting is No, get no marker and no
merged PDF.

## Step 8: Validate the Installation

Share the Expense Report application with test employees and the
Administration application with test administrators before running the
end-to-end checks. Set up run-only access and SharePoint permissions for the
test accounts first.

### Grant Run-Only Access to the Application Flows

The Expense Report application calls two instant flows directly. Users who
can run the application must also have run-only permission on these flows,
or submissions and receipt photos fail.

- **ERAPP - Generate Employee Certification PDF**
- **ERAPP - Generate Expense Attachment PDF From Photo**

For each flow:

1. In Power Automate, open the flow from the **ExpenseReport** solution.
2. In the **Run only users** section, select **Edit**.
3. Add the test employees or the Microsoft Entra security group or Microsoft 365
   group you used to share the Expense Report application.
4. Under **Connections Used**, leave each connection set to
   **Provided by run-only user**.
5. Select **Save**.

Each user is asked to allow the SharePoint and OneDrive for Business
connections the first time they open the application. Users who are added to
the group later receive run-only access automatically.

### Configure SharePoint Site Access

Configure SharePoint permissions for each test account according to its role.

- **Expense Report Users** receive list-level permissions through the configured
  Expense Report access group and use the app without SharePoint site membership
  or guest access.
- **Managers** are SharePoint site **Visitors**.
- **Finance Approvers** are SharePoint site **Members**.
- **Expense Report Administrators** - Add as site **Members**.
- **Auditors** - Add as site **Visitors** when read-only SharePoint access is
  required.
- **Site Owners** - Reserve for Microsoft 365 or SharePoint administrators
  responsible for maintaining the site itself.

Expense Report users should perform normal work through the Expense Report
application. Expense Report Administrators should perform normal configuration
through the **Expense Report Administration** application.

Assign approvers in the application configuration separately from SharePoint site membership. Verify that normal employees can access their own submissions and are denied access to authoritative reports, authoritative items, and the Shared Documents PDF archive. Check the effective archive permissions for Managers and Finance Approvers.

### Verify SharePoint

Confirm that the required SharePoint components were created successfully.

Verify that:

- Expense Report users can use the Expense Report application without being
  granted SharePoint site access.
- Expense Report Administrators are site **Members**.
- Auditors who require read-only SharePoint access are site **Visitors**.
- Expense Report users cannot directly edit authoritative Expense Report data.

If a list or field does not appear to have been created correctly, compare the
deployed schema with **ExpenseReportLists.csv**.

### Verify Power Apps

After importing the exact solution ZIP you plan to deploy, open the employee
app in Power Apps Studio. In **App checker**, select **Recheck all** and review
**Formulas**. Resolve any formula errors before continuing. If you installed
the managed solution, close Power Apps Studio without saving, and report
formula errors to [Virtual Edge Tech](https://virtualedgetech.com/support/report-a-problem)
instead of editing the app.

Open the Expense Report application and confirm that:

- The application starts successfully.
- Configuration data loads.
- An Expense Report can be created.
- Expense Items can be added.
- Receipt documentation can be captured or uploaded.
- Mileage expenses can be entered.
- The Expense Report can be submitted.

Open Expense Report Administration and confirm that:

- Settings can be viewed and updated.
- Expense Categories can be managed.
- Department Approvers can be managed.
- Finance Approvers can be managed.
- Status and Recent Activity can be viewed.
- Restart Approvals is available.
- Authoritative Expense Reports can be reviewed.

### Verify Power Automate

Submit a test Expense Report and confirm that:

1. A single submission header and all expense lines are created, followed by
   one queue item containing the header's SharePoint ID. Confirm that the
   queue item starts **ERMAIN - Process Expense Report Submissions**. Repeat on
   mobile and desktop. Force a line save to fail and verify that no queue
   item is created.
2. Authoritative Expense Report records are created.
3. Supporting documents are associated with the appropriate Expense Items.
4. Department Approval is initiated.
5. Finance Approval is initiated after Department Approval.
6. A user cannot approve their own Expense Report.
7. The final Expense Report PDF is generated.
8. The final report status is updated correctly.
9. Supporting documentation is retained correctly.

Each report can contain up to 19 expense lines. Confirm that **Add Expense**
is disabled after the 19th line on desktop and mobile.

Confirm that receipt files in `Shared Documents/Source Files` are named
`<report number>-<receipt file name>`, for example `ER-0042-01 - Receipt.pdf`.

### Verify the PDF Merge Add-on

If you installed the add-on:

1. Submit a test report with at least two receipts whose pages look different.
2. Approve it at Department and Finance.
3. Within a few minutes, confirm that Shared Documents contains
   `<report number>.pdf` and that the `<report number>.approved` marker has
   been deleted.
4. Open the merged PDF. It should contain the report followed by each receipt,
   in line-number order.
5. Reject a second test report at Finance and confirm that no `.approved`
   marker or merged PDF is created.
6. If no merged PDF appears, check the merge flow's run history and the
   Administration app's **Recent Activity** for Adobe PDF Services warnings or
   errors.

## Step 9: Share the Applications and Configure Site Access

After validation, share the Expense Report applications with the intended
users, approvers, and administrators. Apply the same
[run-only settings](#grant-run-only-access-to-the-application-flows) and
[SharePoint roles](#configure-sharepoint-site-access) to the rollout accounts
or groups.

## Updating Expense Report

Read the release notes before you update. They say whether a release needs extra
steps, such as a change to a SharePoint list. Update when no one is submitting
or approving reports, because flows turn off briefly during an import.

Updating does not require the SharePoint installer. Your settings and reports
stay in the existing SharePoint lists.

> **Warning:** Do not run the installer with `-Force` to update. It can delete
> your Expense Report data. Without `-Force`, the installer skips existing lists
> and does not update their schema, permissions, or seed data.

### Update a Managed Installation

1. Sign in to Power Apps with the account that was used to install Expense
   Report, and select the same environment.
2. Select **Solutions** > **Import solution**, and browse to the new
   `ExpenseReport_<version>_managed.zip`.
3. Keep the default **Upgrade** action. If you are prompted for connections or
   environment variables, select the ones you already use.
4. Select **Import** and wait for it to finish.
5. If you use the PDF Merge add-on and the release includes a new version, import
   `ExpenseReportPDFMergeFeature_<version>_managed.zip` the same way.
6. Confirm that all Expense Report flows are turned on, then submit and approve a
   test report.

Do not edit the managed apps or flows. An edited app or flow keeps using the
edited version, so the update does not take effect for it. If one was edited,
open its **Solution layers**, remove the unmanaged layer, and test again.

### Update an Unmanaged Installation

There is a high risk that updating an unmanaged installation will fail if any
app or flow was changed. Consider
[switching to the managed solutions](#switch-from-unmanaged-to-managed) instead.

1. Finish pending approvals.
2. Write down every change made to the apps and flows. You will have to recreate
   them by hand.
3. Export each solution as **Unmanaged** and keep the files as a reference copy.
4. Open the **ExpenseReport** solution and delete each app and flow that was
   changed. Select **Delete from this environment**, not **Remove from this
   solution**.
5. Import the new unmanaged packages, base solution first. Select the
   connections, SharePoint site, and lists you already use.
6. Select **Publish all customizations**, and confirm that all flows are turned
   on.
7. Recreate your changes.
8. Share any app you deleted again, and set up
   [run-only access](#grant-run-only-access-to-the-application-flows) for any
   application flow you deleted.
9. Submit and approve a test report.

### Switch from Unmanaged to Managed

Your settings and reports are stored in SharePoint and are not part of the
solutions. Keep the SharePoint site, and do not run the installer again.

1. Finish pending approvals. Deleting the flows stops any approval that is still
   running.
2. Export the unmanaged solutions as a reference copy, and write down any changes
   you made. Changes do not carry over to the managed solutions.
3. Write down the environment variable values and who each app is shared with.
4. Remove the unmanaged installation as described in
   [Uninstall an Unmanaged Installation](#uninstall-an-unmanaged-installation).
   Keep the connections.
5. Import `ExpenseReport_<version>_managed.zip`, then the managed add-on if you
   use it. Select the same connections, SharePoint site, and lists.
6. Share the apps again and set up
   [run-only access](#grant-run-only-access-to-the-application-flows).
7. Confirm that all flows are turned on, then submit and approve a test report.

### If a SharePoint List Was Deleted and Recreated

A recreated list is a new list to Power Automate, even when it has the same
name. Flows that start from the old list may stop starting, or report "Cannot
use the changeToken from one object against a different object."

If the list was deleted by mistake, restore it from the SharePoint recycle bin
instead. If it was recreated, the preferred fix is to import the solution again
as new:

- **Managed:** Delete the managed solutions, add-on first, and import them again.
  Select the recreated list when you are prompted for environment variables.
  Then share the apps and set up run-only access again.
- **Unmanaged:** Set the environment variable to the recreated list, delete each
  flow that starts from the list, and import the solution again. Recreate any
  changes by hand.

## Uninstalling Expense Report

Finish pending approvals and save the records you need to keep before you
start. Uninstalling does not delete the SharePoint site, lists, or documents.

### Uninstall a Managed Installation

1. In Power Apps, select **Solutions**.
2. If you installed the PDF Merge add-on, delete **Expense Report PDF Merge
   Feature** first.
3. Delete **ExpenseReport**. This removes its apps and flows.

### Uninstall an Unmanaged Installation

Deleting an unmanaged solution leaves its apps and flows in the environment.
Delete them first, and select **Delete from this environment** for each one.

1. Turn off all Expense Report flows.
2. If you installed the PDF Merge add-on, delete its flow.
3. Delete the two apps.
4. Delete the flows in this order: ERMAIN, ERAPP, ERCHILD, UTIL. If a flow can't
   be deleted, another flow still uses it. Delete that one first.
5. Delete the environment variables and connection references that no other
   application uses.
6. Delete the add-on solution, then the **ExpenseReport** solution.

> **Warning:** Do not delete the SharePoint site, lists, or documents until you
> have saved and checked the records your organization must keep.

## Troubleshooting

For current troubleshooting guidance, known installation issues, FAQs, bug
reporting, and enhancement requests, visit
[Virtual Edge Tech](https://virtualedgetech.com/).

### Known Installation Issues

**Site creation reports "Attempted to perform an unauthorized operation."**
When a script creates the site with PnP.PowerShell's `New-PnPSite` and sets a
time zone in the same command (`-TimeZone`), it can return
`System.UnauthorizedAccessException` even though the site was created. The site
exists, but its time zone stays at the tenant default. This is a timing issue:
SharePoint does not yet recognize the new site's owner when PnP connects to set
the time zone. It is not a permissions problem.

To recover, either:

- Wait a few minutes and run the site creation command again. It usually
  succeeds the second time.
- Or keep the site that was created. Open
  `<site URL>/_layouts/15/regionalsetng.aspx`, select the correct time zone,
  and select **OK**. Then continue with Step 2, using the site URL in
  `-SharePointSiteUrl` when you run the installer.

## Related Documentation

- [README.md](README.md) - Product overview, requirements, and support
- [ADMINISTRATION.md](ADMINISTRATION.md) - Configuration and ongoing administration
- [ARCHITECTURE.md](ARCHITECTURE.md) - High-level solution and operational architecture
- [SHAREPOINT.md](SHAREPOINT.md) - SharePoint data model and access behavior
- [FLOWS.md](FLOWS.md) - Power Automate flow inventory and troubleshooting

