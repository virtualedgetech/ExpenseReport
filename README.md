# Expense Report

**Expense Report** is a free, open-source Microsoft Power Platform solution from
**Virtual Edge Technologies LLC** ([Virtual Edge Tech](https://virtualedgetech.com/))
for submitting, reviewing, approving, and managing employee expense reports.

The solution uses **Microsoft Power Apps**, **Power Automate**, and
**SharePoint Online** and can be deployed within an organization's existing
Microsoft 365 environment.

## Features

- Desktop and mobile expense reporting from a single Power Apps application
- Multiple Expense Items per report
- Receipt capture using PDF upload or a device camera
- Supporting receipt and mileage documentation
- Mileage reimbursement calculations and route documentation
- Two-stage Department and Finance approval
- Self-approval prevention and alternate approvers
- Configurable expense categories and approvers
- Expense Report PDF generation
- Approval history included in the final Expense Report PDF
- Optional Microsoft Entra ID integration
- Optional merging of receipt and mileage documentation into the final PDF
  for approved reports when merging is enabled
- Department approval reminders at 3 and 5 business days
- Approval timeout warnings and timeout monitoring
- Administrator-initiated approval restart without employee resubmission
- Administrative configuration through Power Apps

For additional product and feature information, visit
[Virtual Edge Tech](https://virtualedgetech.com/).

## Applications

The Expense Report solution includes two Power Apps applications.

### Expense Report

The primary application for employees to create, submit, and track Expense
Reports. Each Expense Report can contain up to 19 expense lines.

Department Approvers also use the **Manager Dashboard** in this application to
review Expense Reports for which they have approval authority.

### Expense Report Administration

The administration application is used by Expense Report Administrators to
configure and monitor the solution, manage approvers and expense categories,
restart stalled approval workflows, review recent operational activity, and
review authoritative Expense Report records.

### Report History

The Expense Report app (My Requests and the
Manager Dashboard) and the Expense Report Administration app show the 2,000
most recent expense reports. Older reports stay in the **Expense Report
Submissions** and **Expense Reports** lists, and their report PDFs and receipts
stay in the `Shared Documents/Source Files` folder. Nothing is deleted. To find
an older report, open those lists or the Source Files folder in SharePoint and
filter or sort by report number or date. The installer excludes the site from
search, so the search box won't find them. Status counts in the Administration app cover only the 2,000
most recent reports. At about 1,000 reports a year, that is roughly two years
of history in the apps.

We recommend installing the optional PDF Merge add-on and setting **Merge
Receipts into Final PDF** to Yes. Each approved report then gets one PDF,
`<report number>.pdf` in Shared Documents, that contains the report and all of
its receipts. That single file is a complete record that is easy to find and
to copy to a long-term archive. The add-on requires Power Automate Premium and
an Adobe PDF Services account. See [FLOWS.md](FLOWS.md#pdf-merge).

## Approval Process

Expense Reports follow a two-stage approval process:

**Department Approval -> Finance Approval**

The solution supports multiple and alternate approvers and prevents employees
from approving their own Expense Reports.

During Finance Approval, the submitting employee is excluded from the eligible
Finance Approvers. If no eligible Finance Approver remains, the Expense Report
requires administrative attention.

During approval, the Expense Report PDF and supporting receipt and mileage
documentation are provided to approvers for review.

The solution sends reminders for pending Department approvals. Each email links
to the current Department approval request. A separate flow checks pending
Department and Finance approvals for timeout warnings and errors. Administrators
can restart an approval without requiring the employee to resubmit the report.

See [ADMINISTRATION.md](ADMINISTRATION.md) for operational details.

## Security Model

Expense Report separates **application access**, **SharePoint site access**, and
**authoritative Expense Report data**.

- **Expense Report Users** receive list-level permissions through the configured
  Expense Report access group and use the app without SharePoint site membership
  or guest access.
- **Managers** are SharePoint site **Visitors**.
- **Finance Approvers** are SharePoint site **Members**.
- **Expense Report Administrators** are SharePoint site **Members**.
- **Auditors** who require read-only SharePoint access are site **Visitors**.
- **Site Owners** are reserved for Microsoft 365 or SharePoint administrators
  responsible for maintaining the site itself.

Expense Report users work through the Expense Report application and do not
directly edit authoritative Expense Report data.

Routine configuration and administration are performed through the
**Expense Report Administration** application. Direct SharePoint access is
primarily intended for troubleshooting, recovery, repair, or read-only audit
activity.

See [SHAREPOINT.md](SHAREPOINT.md) for additional information.

## Installation

The supplied **Install-VETExpenseReport.ps1** script provisions SharePoint.
Download the solution packages from the [v1.0.0 release](../../releases/tag/v1.0.0);
they are not stored in the repository files.
The unmanaged base package, `ExpenseReport_1_0_0_44.zip`,
contains both canvas apps and 12 flows. The employee app saves the submission
header and expense lines, then creates an **Expense Report Submission Queue**
item to start processing. The optional PDF merge flow ships separately in
`ExpenseReportPDFMergeFeature_1_0_0_9.zip`.

See [INSTALL.md](INSTALL.md) for complete installation and validation
instructions.

## Requirements

Expense Report requires a Microsoft 365 tenant with the services and setup below.

- Microsoft Power Apps
- Microsoft Power Automate
- A Power Platform environment with a Microsoft Dataverse database
- SharePoint Online
- PowerShell 7.4 or later, subject to the selected PnP.PowerShell version's requirements
- **VET.SharePointProvisioning 1.1.0 or later** and its PnP.PowerShell dependency
- A Microsoft Entra application registration that can be used by
  PnP.PowerShell for interactive SharePoint authentication
- OneDrive for Business for the flow service account and for each Expense
  Report user. The PDF flows write temporary HTML files to a `Temp` folder in
  OneDrive and delete them after conversion.

Installation was tested with PnP.PowerShell 3.5.0.

Microsoft Entra ID integration within Expense Report is optional. The Microsoft
Entra application registration used by the installer for PnP.PowerShell
authentication is separate from the optional Expense Report Entra ID
integration.

For shared module setup, authentication, CSV rules, and provisioning behavior,
see the [VET.SharePointProvisioning documentation](https://github.com/virtualedgetech/VET.SharePointProvisioning/blob/948471ec02dec8d80c17c1f3c86bf89979eccc45/README.md).
Follow [INSTALL.md](INSTALL.md) for the Expense Report package and installation
steps; the module is installed separately.

### Power Automate Premium

Standard report PDF generation is included in the base solution. The separate
PDF Merge add-on uses the premium Adobe PDF Services connector. The base
solution has no Adobe dependency. [Adobe PDF Services connector](https://learn.microsoft.com/connectors/adobepdftools/)

Organizations are responsible for ensuring that their Microsoft 365 and Power
Platform licensing meets Microsoft's licensing requirements.

## Administration

All supported Expense Report configuration and routine administration is
performed through the **Expense Report Administration** application.

The Administration application provides access to:

- Status and Recent Activity
- Restart Approvals
- Settings
- Expense Categories
- Department Approvers
- Finance Approvers
- Authoritative Expense Reports

See [ADMINISTRATION.md](ADMINISTRATION.md) for administration and operational
guidance.

## Documentation Scope

The Expense Report documentation is intended for Microsoft 365 administrators
responsible for installing, configuring, operating, maintaining, and supporting
the released application.

The documentation covers the deployment process, required SharePoint
components, administration, security model, licensing considerations,
operational dependencies, validation, and troubleshooting information needed
to use and support the application as provided.

The release package also includes **ExpenseReportLists.csv**, which contains the
authoritative SharePoint list and field definitions used by the provisioning
process.

The documentation is not intended as a developer guide for modifying,
extending, or redesigning the Power Apps applications, Power Automate flows, or
underlying solution architecture.

## Documentation

- [INSTALL.md](INSTALL.md) - Installation and validation procedures
- [ADMINISTRATION.md](ADMINISTRATION.md) - Configuration and ongoing administration
- [ARCHITECTURE.md](ARCHITECTURE.md) - High-level solution and operational architecture
- [SHAREPOINT.md](SHAREPOINT.md) - SharePoint data model and access behavior
- [FLOWS.md](FLOWS.md) - Power Automate flow inventory and troubleshooting
- **ExpenseReportLists.csv** - Authoritative SharePoint list and field definitions

## Support

Problems and enhancement requests are tracked on the
[Virtual Edge Tech](https://virtualedgetech.com/) website, not in GitHub Issues,
so they can be tracked consistently across applications and installations.

- [Report a problem](https://virtualedgetech.com/support/report-a-problem)
- [Request an enhancement](https://virtualedgetech.com/support/request-an-enhancement)
- [Known issues](https://virtualedgetech.com/support/known-issues)
- [FAQs and help](https://virtualedgetech.com/support/faqs)

When reporting a problem, include the Expense Report version, the affected
component, the error message or observed behavior, and relevant Power Apps or
Power Automate run information when available. Remove credentials, tenant
identifiers, and personal data from screenshots and logs.

Expense Report is provided free under the MIT License, as is. Every report is
reviewed, but a fix or response time is not guaranteed. For guaranteed help,
see [Installation Assistance and Professional Services](#installation-assistance-and-professional-services).

## Installation Assistance and Professional Services

Expense Report is free, open-source software and can be installed independently
using the supplied installation package and documentation.

Virtual Edge Technologies LLC also provides optional, cost-effective
professional services for organizations that prefer assistance with deployment.
Services may include:

- Installation and configuration of Expense Report in an existing Microsoft 365
  environment.
- Inclusion of Expense Report as part of a broader SharePoint configuration or
  Microsoft 365 solution implementation for a department, team, committee, or
  organization.

Professional services are optional and separate from the open-source software
license. Organizations can continue to operate and maintain the application
without an ongoing Virtual Edge Tech software subscription or support
relationship.

## License

Expense Report is open-source software licensed under the **MIT License**.

You may use, copy, modify, and distribute the software, including for commercial
use, provided you retain the copyright and license notice. The software is
provided without warranty. See [LICENSE](LICENSE) for complete license terms.

## About Virtual Edge Tech

[Virtual Edge Technologies LLC](https://virtualedgetech.com/), also known as
**Virtual Edge Tech**, provides Microsoft 365 solutions and business process
automation services and develops selected open-source Microsoft 365 and Power
Platform applications and deployment components.

