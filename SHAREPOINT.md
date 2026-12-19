# Expense Report SharePoint

This document provides an administrator-oriented overview of the SharePoint
components used by Expense Report.

It explains the purpose of the SharePoint site, how the Expense Report lists
are grouped and related, and the access behavior expected when supporting the
deployed application.

It does not duplicate the complete SharePoint field-level schema or describe
how to customize the data model.

## SharePoint Site

Expense Report uses SharePoint Online to store application configuration,
submission data, authoritative Expense Report records, and supporting
information used by Power Apps and Power Automate.

A dedicated SharePoint site is recommended so that Expense Report data,
configuration, and administrative access can be managed independently from
unrelated SharePoint content.

Expense Report application access and SharePoint site access are separate.

- **Expense Report Users** receive list-level permissions through the configured
  Expense Report access group and use the app without SharePoint site membership
  or guest access.
- **Managers** are SharePoint site **Visitors**.
- **Finance Approvers** are SharePoint site **Members**.
- Expense Report Administrators are site **Members**.
- Auditors who require read-only SharePoint access are site **Visitors**.
- Site Owners are Microsoft 365 or SharePoint administrators responsible for
  maintaining the site itself.

Routine configuration is performed through the **Expense Report
Administration** application.

Direct SharePoint access is primarily intended for troubleshooting, recovery,
repair, or read-only audit activity.

## SharePoint List Definitions

The Expense Report release includes **ExpenseReportLists.csv**, which contains
the authoritative SharePoint list and field definitions used by the provisioning
process.

Use this file for Expense Report's exact list names, fields, lookup relationships,
and choice values. For the shared CSV format, supported types, and list-level
settings, see the [module CSV reference](https://github.com/virtualedgetech/VET.SharePointProvisioning/blob/948471ec02dec8d80c17c1f3c86bf89979eccc45/README.md#list-definition-csv).

This document explains how the lists are used and related. It does not duplicate
the complete field-level schema contained in **ExpenseReportLists.csv**.

## SharePoint List Groups

### Configuration Lists

Configuration lists include:

- **Expense Report Settings**
- **Expense Categories**
- **Department Approvers**
- **Finance Approvers**

These lists are configured through the **Expense Report Administration**
application. Administrators should not normally edit them directly in
SharePoint.

### Submission Lists

Submission lists contain the user-editable staging data created while an
employee prepares and submits an Expense Report.

The submission lists are:

- **Expense Report Submissions**
- **Expense Report Submission Items**
- **Expense Report Submission Attachments**
- **Expense Report Submission Queue**

The queue contains **Expense Report Number** (`Title`, Text) and
**Expense Report Submission ID** (`ExpenseReportSubmissionID`, Number).
The ID references the item in **Expense Report Submissions**. The queue
item has its own SharePoint ID. Operational and final reporting use the
authoritative lists.

The **Manager Dashboard** in the Expense Report application uses the
**Expense Report Submissions** list to show Department Approvers the Expense
Reports for which they have approval authority.

### Authoritative Lists

The authoritative lists are:

- **Expense Reports**
- **Expense Report Items**

These records are created and maintained by the solution after submission
processing.

The **Expense Reports** screen in the Expense Report Administration application
uses the authoritative Expense Reports data for administrative review.

Expense Report users do not directly edit authoritative Expense Report data.

### Administrative and Event Data

The installer provisions two additional lists defined in **ExpenseReportLists.csv**:

- **Expense Report Approval Restarts** - Report number, report ID, and restart reason.
- **Expense Report Events** - Event message, date/time, type, severity, report number,
  source, and additional details.

### Approval Tracking Fields

The current schema includes **Approval Expired** as a Report Status choice on
Expense Reports and Expense Report Submissions. Expense Reports also contains
Approval Cycle, Approval Start Date, Current Approver Emails, Department Approval
Link, and Finance Approval Link. Compare these stored values with Power Automate
run history when investigating approval problems.

## Data Flow

The normal processing sequence is:

```text
Power Apps
    |
    v
Submission Lists
    |
    v
Expense Report Submission Queue
    |
    v
Power Automate
    |
    v
Authoritative Expense Report Lists
    |
    v
Approval and Administrative Processing
```

An employee creates and edits an Expense Report through Power Apps. Working
information is stored in the submission lists.

After saving the submission header and lines, the app creates a queue item.
Power Automate triggers on queue item creation, loads the original submission
by its SharePoint ID, and creates the authoritative report and item records.

## List Relationships

At a high level:

- Expense Report Items belong to an Expense Report.
- Submission Items belong to an Expense Report Submission.
- Submission Attachments are associated with the corresponding submission.
- Configuration lists provide values and processing information used by the
  applications and flows.

For exact field names, lookup definitions, and schema details, refer to
**ExpenseReportLists.csv**.

## Expected Access Behavior

The expected access model is:

- **Expense Report Users** receive list-level permissions through the configured
  Expense Report access group and use the app without SharePoint site membership
  or guest access.
- **Managers** are SharePoint site **Visitors**.
- **Finance Approvers** are SharePoint site **Members**.
- Expense Report Administrators are site Members and perform normal
  configuration through the Expense Report Administration application.
- Auditors are site Visitors when read-only SharePoint access is required.
- Site Owners are reserved for Microsoft 365 or SharePoint administrators
  responsible for maintaining the site.
- Expense Report users do not directly edit authoritative Expense Report data.
- Direct SharePoint access is normally limited to troubleshooting, recovery,
  repair, or audit activity.

The installer delegates permission configuration to the module using the first
row of each list in `ExpenseReportLists.csv`. See the shared
[permission reference](https://github.com/virtualedgetech/VET.SharePointProvisioning/blob/948471ec02dec8d80c17c1f3c86bf89979eccc45/README.md#permissions) for exact semantics.

The CSV grants the Expense Report access group **Read** on Expense Report Settings, Expense Categories, and Department Approvers. It grants **ContributeOwnItems** on Expense Report Submissions, Expense Report Submission Items, Expense Report Submission Attachments, and Expense Report Submission Queue. It grants **None** on Expense Reports, Expense Report Items, Finance Approvers, Expense Report Approval Restarts, and Expense Report Events.

The CSV grants site Members **Read** on the authoritative Expense Reports and Expense Report Items lists. Effective access also depends on site membership and other SharePoint grants. The flows write PDFs to the Shared Documents library, which has its own effective permissions. Verify what Managers and Finance Approvers can access there during installation.

The restart list uses **Unchanged** for site Members and **None** for the
Expense Report access group. The schema leaves effective access to existing
or inherited permissions. Verify that the designated Finance manager can
create a restart request and that ordinary users lack that permission.

## Installation Validation

After installation, verify that:

- The required SharePoint lists were created successfully.
- The Expense Report application can load configuration data.
- An Expense Report user can create and submit an Expense Report without
  SharePoint site access.
- A submission header and all lines save before a queue item is created.
- The queue item's **Expense Report Submission ID** equals the header's
  SharePoint ID.
- Power Automate creates the corresponding authoritative Expense Report data.
- A normal employee can access their own submissions and is denied direct
  access to authoritative reports, authoritative items, and the PDF archive.
- Expense Report Administrators are site Members.
- Auditors who require read-only SharePoint access are site Visitors.

If a list or field does not appear to have been created correctly, compare the
deployed SharePoint schema with **ExpenseReportLists.csv**.

## Troubleshooting

When troubleshooting a SharePoint-related problem:

- Verify that the expected list exists.
- Compare the list and field definitions with **ExpenseReportLists.csv**.
- Confirm that the Expense Report or Expense Report Administration application
  can read the required data.
- Confirm that submission records are being created when users submit Expense
  Reports.
- If submission data exists but authoritative data is not created, review the
  corresponding Power Automate flow.
- Use direct SharePoint list access only when needed to diagnose, recover, or
  repair the solution.

For current FAQs, Known Problems, troubleshooting guidance, bug reporting, and
enhancement requests, visit
[Virtual Edge Tech](https://virtualedgetech.com/).

## Related Documentation

- [README.md](README.md) - Product overview, requirements, and support
- [INSTALL.md](INSTALL.md) - Installation and validation procedures
- [ADMINISTRATION.md](ADMINISTRATION.md) - Configuration and ongoing administration
- [ARCHITECTURE.md](ARCHITECTURE.md) - High-level solution and operational architecture
- [FLOWS.md](FLOWS.md) - Power Automate flow inventory and troubleshooting

