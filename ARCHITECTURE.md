# Expense Report Architecture

This document provides an operational architecture overview of the
**Expense Report** Microsoft Power Platform solution from
**Virtual Edge Technologies LLC**
([Virtual Edge Tech](https://virtualedgetech.com/)).

It is intended for Microsoft 365, Power Platform, and SharePoint administrators
responsible for installing, maintaining, supporting, and troubleshooting the
released solution.

It explains the major solution components, data flow, security boundaries, and
dependencies needed to understand normal operation and diagnose problems. It is
not intended as developer documentation for modifying or extending the
application.

## Solution Overview

Expense Report is built using:

- Microsoft Power Apps
- Microsoft Power Automate
- SharePoint Online
- Optional Microsoft Entra ID integration

At a high level:

```text
Power Apps -> Submission Lists -> Power Automate -> Authoritative Lists -> Approval Processing
```

Power Apps also invokes Power Automate flows directly when backend processing is
required.

This separation allows users to create and update their own Expense Reports
without requiring direct access to the authoritative Expense Report data used
for administration and final reporting.

## Power Platform Solution

The base solution, **ExpenseReport**, includes the
**Expense Report** and **Expense Report Administration** canvas apps and 12
Power Automate flows. The separate **Expense Report PDF Merge Feature** solution
includes one optional receipt merge flow. Both are released as managed
(recommended) and unmanaged packages.
See [INSTALL.md](INSTALL.md) for test import steps and [FLOWS.md](FLOWS.md) for
the flow inventory.

## SharePoint Data Model

SharePoint Online provides the persistent data store for Expense Report.

The SharePoint lists are divided into three primary functional groups:

1. **Configuration lists**
2. **Submission lists**
3. **Authoritative data lists**

The exact list and field definitions are supplied in
**ExpenseReportLists.csv**. The installer passes that definition to
`New-VETSharePointApplication` in VET.SharePointProvisioning 1.1.0 or later.
See the [shared provisioning documentation](https://github.com/virtualedgetech/VET.SharePointProvisioning/blob/948471ec02dec8d80c17c1f3c86bf89979eccc45/README.md) for module behavior
and [INSTALL.md](INSTALL.md) for application installation steps.

### Configuration Lists

Configuration lists include:

- Expense Report Settings
- Expense Categories
- Department Approvers
- Finance Approvers

Configuration is managed through the **Expense Report Administration**
application rather than by directly editing SharePoint lists during normal
operation.

### Submission Lists

Submission lists contain the user-editable staging data used by the Expense
Report application.

These include:

- Expense Report Submissions
- Expense Report Submission Items
- Expense Report Submission Attachments
- Expense Report Submission Queue

Submission records are not the authoritative Expense Report records used for
administration and final reporting.

The **Manager Dashboard** in the Expense Report application uses the
**Expense Report Submissions** data to show Department Approvers the reports for
which they have approval authority.

### Authoritative Data Lists

The authoritative lists include:

- Expense Reports
- Expense Report Items

Power Automate creates and updates the authoritative records as part of
application processing.

The **Expense Reports** screen in the Expense Report Administration application
uses the authoritative Expense Reports data for administrative review.

## Submission and Authoritative Data Flow

When an employee prepares an Expense Report, the Expense Report application
writes the working data to the submission lists.

Both Submit buttons call the same app routine. The app saves the header,
assigns its report number using the SharePoint ID, saves the expense lines,
and creates a queue item. The queue stores the report number and the numeric
**Expense Report Submission ID**. Creating that item triggers the submission
flow, which loads the header by ID and reads its lines by report number
before creating the authoritative records.

```text
Expense Report Power App
         |
         v
   Submission Lists
         |
         v
   Submission Queue
         |
         v
   Power Automate
         |
         v
  Authoritative Lists
         |
         v
  Approval Processing
```

If submission data exists but the expected authoritative Expense Report does
not, submission processing should be investigated.

## Security Model

Expense Report separates application access from SharePoint site access.

- **Expense Report Users** receive list-level permissions through the configured
  Expense Report access group and use the app without SharePoint site membership
  or guest access.
- **Managers** are SharePoint site **Visitors**.
- **Finance Approvers** are SharePoint site **Members**.
- **Expense Report Administrators** are SharePoint site **Members**.
- **Auditors** requiring read-only SharePoint access are site **Visitors**.
- **Site Owners** are Microsoft 365 or SharePoint administrators responsible
  for maintaining the site itself.

Expense Report users work through the Expense Report application and do not
directly edit authoritative Expense Report records.

This model favors simple administration for small organizations over
fine-grained access:

- The Manager Dashboard shows each manager only the reports they can approve.
  Because Managers are site Visitors, a manager who opens the SharePoint site
  directly can read all Expense Reports.
- Finance Approvers and Administrators are site Members and can edit lists
  directly. Limit membership to trusted staff.
- Use a dedicated SharePoint site for Expense Report so these site roles grant
  no access to other content. Keep it separate from any portal hub.
- The installer excludes the site from search results, so Managers do not
  find other employees' reports through Microsoft 365 search. This does not
  change what they can read on the site itself.

Expense Report Administrators perform routine configuration and administration
through the Expense Report Administration application. Direct SharePoint access
is primarily intended for troubleshooting, recovery, repair, or audit activity.

## Approval Processing

Expense Reports use a two-stage approval process:

```text
Department Approval -> Finance Approval
```

Department Approvers are determined by Expense Report configuration.

After Department Approval completes successfully, the Expense Report proceeds
to Finance Approval.

The approval process supports multiple and alternate approvers and prevents
employees from approving their own Expense Reports.

During Finance Approval, the submitting employee is excluded from the eligible
Finance Approvers. If no eligible Finance Approver remains, the report requires
administrative attention.

The Expense Report Administration application provides a supported
**Restart Approvals** function for recovering stalled approval workflows without
requiring the employee to resubmit the Expense Report.

### Approval Flow Dependencies

**ERMAIN - Process Expense Report Approvals** calls
**ERCHILD - Process Expense Report Approvals**. The child flow coordinates
approval processing and calls the standard PDF generation and settings flows.
PDF generation also retrieves settings through the shared settings child flow.

**ERMAIN - Process Department Approval Reminders** calls
**UTIL - Calculate Business Days** to determine reminder timing.

### Approval Monitoring and Reminder Processing

The Department reminder flow runs weekdays at 11:00 UTC. It checks
pending Department approvals and sends email at 3 and 5 business days with
the current Department approval link. A separate flow runs daily at 10:00 UTC
and checks pending Department and Finance approvals for timeouts. A third
flow, **ERMAIN - Generate Expense Approval Action Report**, runs daily at
12:00 UTC and emails Finance Approvers a summary of approvals that need action.

Scheduled flows use UTC so their run times do not shift with daylight saving
time. Changing a flow's Recurrence trigger is a change to the solution. Keep the
default schedules with the managed solutions. With the unmanaged solutions, a
changed schedule must be set again after an update.

Department and Finance share a 14-calendar-day approval window measured from
the start of the current approval cycle. Finance has the time remaining when
Department approves the report. If the report is still pending on day 12, the
timeout flow records a Warning event. On day 14, it writes **Approval Expired**
to the authoritative report and employee submission, then records an Error event
after both writes. The Administration restart gallery includes expired reports.

When an approval is restarted, the current approval information is replaced
with information for the new approval and the approval start date is reset.
This prevents reminder processing from continuing to use the superseded
approval.

Operational reminder, timeout-warning, and timeout events can
be recorded in Recent Activity for administrative monitoring.

Approval reminder events are generated by
**ERMAIN - Process Department Approval Reminders**. Timeout warning and
timeout events are generated by
**ERMAIN - Process Approval Timeouts**.

Reminder and timeout event details can include the Expense Report Number,
Employee Name, Department, Business Purpose, Total Amount, Submitted Date,
Approval Cycle, Approval Start Date, Pending Business Days, and Current Approver
Emails. This provides a diagnostic snapshot of the approval state when the
event was created.

## Expense Report PDF Generation

Expense Report generates PDF documents for use during approvals and for
retention with the Expense Report.

During Department and Finance approval, the Expense Report PDF and supporting
receipt and mileage documentation are provided to approvers for review.

### Optional PDF Merge

The separately imported add-on watches Shared Documents for a new
`.approved` marker, reads the report PDF and matching receipt PDFs from
`Shared Documents/Source Files`, and calls Adobe PDF Services. The merge
flow is event-triggered. The base solution creates the marker only when
**Merge Receipts into Final PDF** is Yes and the report is Approved. See
[FLOWS.md](FLOWS.md#pdf-merge).

PDF merge processing retries through the Europe Adobe PDF Services service if
the U.S. service fails. The U.S. failure and failover are recorded as a Warning;
a subsequent Europe failure is recorded as an Error in Recent Activity. Events
identify the report, source flow, and diagnostic details.

## Microsoft Entra ID Integration

Microsoft Entra ID integration within Expense Report is optional.

When enabled, Expense Report can use Microsoft 365 directory information,
including employee organizational information used by approval processing.

The Microsoft Entra application registration used by the installation process
for PnP.PowerShell authentication is separate from whether Expense Report's
optional Entra ID integration is enabled.

## Operational Monitoring

The Expense Report Administration **Status** page provides operational summary
information and Recent Activity events.

Recent Activity can include approval reminders, 12-calendar-day approval
timeout warnings, 14-calendar-day timeout errors, recoverable approver
conditions, and Adobe PDF Services warnings and errors.

Use the Status page as the first operational checkpoint when investigating an
Expense Report problem.

## Troubleshooting Orientation

When diagnosing a problem, identify the stage at which expected processing
stopped:

1. **Power Apps** - Did the user create or submit the Expense Report?
2. **Submission lists** - Was the expected submission data created?
3. **Submission processing** - Did Power Automate process the submission?
4. **Authoritative lists** - Were the Expense Report and Expense Report Items
   created or updated?
5. **Approval processing** - Was the expected approval started and completed?
6. **Document processing** - Were required PDFs and supporting documents
   generated or attached?
7. **Recent Activity** - Was a warning, error, or recoverable condition logged?

For current FAQs, Known Problems, troubleshooting guidance, bug reports, and
enhancement requests, use the support resources on the Virtual Edge Tech
website.

## Related Documentation

- [README.md](README.md) - Product overview, requirements, and support
- [INSTALL.md](INSTALL.md) - Installation and validation procedures
- [ADMINISTRATION.md](ADMINISTRATION.md) - Configuration and ongoing administration
- [SHAREPOINT.md](SHAREPOINT.md) - SharePoint data model and access behavior
- [FLOWS.md](FLOWS.md) - Power Automate flow inventory and troubleshooting

