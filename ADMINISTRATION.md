# Expense Report Administration

This document provides an administrator-oriented guide to the
**Expense Report Administration** application.

All supported Expense Report configuration and routine administration is
performed through the **Expense Report Administration** application.
Administrators should not directly edit the underlying SharePoint lists during
normal operation.

Direct SharePoint access is intended primarily for troubleshooting, recovery,
repair, or read-only audit activity.

## Administrator Access

Expense Report Administrators are expected to be **Members** of the Expense
Report SharePoint site.

- **Expense Report Users** receive list-level permissions through the access
  group configured by the SharePoint installer. They can use the app without
  SharePoint site membership or guest access. See the
  [installer parameter reference](INSTALL.md#installer-parameter-reference) for
  the `-AccessGroupName` option and its default.
- **Managers** are SharePoint site **Visitors**.
- **Finance Approvers** are SharePoint site **Members**.

Auditors who require read-only access to Expense Report SharePoint content are
added as site **Visitors**.

Configure Department and Finance approval assignments in the application. SharePoint site membership controls site and list access.

Site Owners are reserved for Microsoft 365 or SharePoint administrators
responsible for maintaining the SharePoint site itself.

The Expense Report service account owns the shared Power Automate connections
used by automated and child flows. For account setup and permissions, see
[Set up the Expense Report service account](INSTALL.md#set-up-the-expense-report-service-account).

## Administration Application Areas

The Expense Report Administration application provides the following primary
areas:

- **Status**
- **Restart Approvals**
- **Settings**
- **Expense Categories**
- **Department Approvers**
- **Finance Approvers**
- **Expense Reports**

These areas provide the supported interface for routine configuration,
monitoring, approval recovery, and administrative review.

## Status

The **Status** page provides a summary of current Expense Report activity and a
**Recent Activity** log of important operational events.

Administrators should use this page as the first place to check when reviewing
approval delays, workflow problems, configuration issues, or other application
events.

The summary area includes current status counts such as Submitted, Pending
Department Approval, Pending Finance Approval, and recent Approved and Rejected
Expense Reports.

### Recent Activity

Recent Activity records operational events that may be useful for monitoring
and troubleshooting.

Events can include:

- Approval reminder emails being sent.
- Approval timeout warnings.
- Approval timeouts.
- Recoverable workflow conditions, such as no eligible Department Approver or
  Finance Approver being available.
- Adobe PDF Services warnings when the U.S. service fails and processing is
  retried through the Europe service.
- Adobe PDF Services errors when the Europe service also fails.

Recent Activity entries help the administrator understand what occurred and
whether administrative action may be required.

### Approval Reminders and Timeout Monitoring

Expense Report automatically monitors Expense Reports that are awaiting
approval.

Approval timing is based on the start of the current approval cycle. Department
and Finance share the same 14-calendar-day window. Finance has the time
remaining when Department approves the report. Restarting approval begins a
new cycle and resets the approval start date for reminders and timeouts.

#### Approval Reminders

The Department reminder flow runs weekdays at 11:00 UTC (6:00 a.m. Eastern
Standard Time, 7:00 a.m. during daylight saving time) and sends
emails to current Department approvers at 3 and 5 business days. Business days
are Monday through Friday. Each email includes the current Department approval
link. Restarting an approval resets reminder timing.

#### Approval Action Report

Every day at 12:00 UTC (7:00 a.m. Eastern Standard Time), enabled Finance
Approvers receive an email listing expired approvals, reports pending Finance
approval, and Department approvals that have been pending for more than 10
days.

#### Approval Timeout Warning and Timeout

If a report is still pending 12 calendar days into its approval cycle,
Expense Report records a warning that it is approaching the 14-calendar-day
timeout.

At 14 calendar days, the flow updates the report and submission to
**Approval Expired** and records an error after both writes succeed. Review
Recent Activity and check both statuses when investigating a timeout.

The 12-day warning applies to both Department and Finance approvals. The event
message identifies the current approval stage and the affected Expense Report.

A timed-out approval does not require the employee to resubmit the Expense
Report. After the underlying issue is reviewed or corrected, an Expense Report
Administrator can use **Restart Approvals** to begin a new approval cycle.

### Event Severity

Recent Activity uses severity levels to distinguish informational events from
conditions that may need attention.

**Information** events record normal operational activity, including the
3-business-day and 5-business-day approval reminder emails.

**Warning** events identify conditions that warrant administrator awareness,
including an approval that remains pending after 12 calendar days and is
approaching the 14-calendar-day timeout.

**Error** events identify conditions where automated processing could not
complete successfully and administrator attention may be required. An approval
that times out after 14 calendar days is recorded as an Error event.

Approval reminder and timeout events identify the affected Expense Report and
can include operational details such as:

- Expense Report Number
- Employee Name
- Department
- Business Purpose
- Total Amount
- Submitted Date
- Approval Cycle
- Approval Start Date
- Pending Business Days
- Current Approver Emails

The event source identifies the Power Automate flow that created the event. For
example, approval reminder events are created by
**ERMAIN - Process Department Approval Reminders**. Timeout warning and
timeout events are created by **ERMAIN - Process Approval Timeouts**.

Administrators should review the **Status** page before restarting an approval
or changing configuration. Recent Activity may identify the reason processing
stalled and indicate what should be corrected before recovery action is taken.

## Restart Approvals

The **Restart Approvals** screen allows an Expense Report Administrator to
restart the approval workflow for an existing Expense Report without requiring
the employee or administrator to resubmit the Expense Report. The gallery
includes pending Department approvals, pending Finance approvals, and
**Approval Expired** reports. The Finance manager needs access to the
Administration app and permission to create items in **Expense Report
Approval Restarts**. Verify the request was saved and a replacement link
was issued. A late decision may count while the original request remains
current and the approval service accepts it.

This capability is intended for situations where an approval has stalled or can
no longer continue normally, such as an unavailable approver, an approval that
timed out, or a workflow problem that has been corrected.

Before restarting an approval, correct the condition that prevented the
previous approval from completing.

Examples include:

- Enabling an approver who should now receive approvals.
- Enabling a temporary or alternate approver.
- Correcting Department Approver or Finance Approver configuration.
- Resolving a Power Automate connection or workflow problem.

Restarting begins a new approval cycle for the existing Expense Report. The
submitted Expense Report and its data remain in place, and the employee does
not need to resubmit the report.

Restarting an approval resets the approval start date used for reminder and
timeout processing.

## Settings

Use the **Settings** screen to configure organization-wide Expense Report
behavior.

All supported application settings are maintained through the Expense Report
Administration application rather than by directly editing the underlying
SharePoint list.

The Settings screen includes items such as:

- Organization Short Name
- Time Zone
- Mileage Rate
- Use Entra ID
- Mileage Route PDF Policy
- Merge Receipts into Final PDF

The application provides a description of each setting on-screen.

Supported time-zone selections are Eastern, Central, Mountain, Arizona, Pacific,
Alaska, Hawaii, and Puerto Rico.

### Initial Settings Review

The installer generates initial settings from the organization details,
time zone, mileage rate, and site URL supplied at installation. It loads
these defaults for newly created or recreated lists. Use the Administration
app to review existing settings. PDF merging starts disabled and self-approval
protection starts enabled. Confirm that the deployed app and flows honor the
selected settings before sharing the app with employees.

### Merge Receipts into Final PDF

Each Expense Report is limited to 19 expense lines, whether or not merging is
enabled. Adobe's Combine PDF operation accepts up to 20 files, so a merged PDF
can hold the report and up to 19 receipts. Employees who need more lines submit
a second Expense Report.

Standard report PDFs are generated by the base solution. Receipt merging is
provided by the separate `ExpenseReportPDFMergeFeature_1_0_0_9.zip` add-on,
which uses premium Adobe PDF Services. When this setting is Yes, each report
that Finance approves gets a `<report number>.approved` marker file in Shared
Documents, which starts the add-on. When it is No, or the report is rejected,
no marker is created. The add-on deletes the marker as soon as it starts
processing the report, so markers do not build up in Shared Documents. The
report's receipt files stay in `Shared Documents/Source Files`.

If the U.S. Adobe PDF Services service fails, processing retries through the
Europe service and records a Warning event. If the Europe service also fails,
processing records an Error event. Events identify the Expense Report and the
source flow, with additional error details for troubleshooting.

The same events appear when the organization reaches Adobe's monthly Document
Transaction limit. See
[Set Up Adobe PDF Services](INSTALL.md#set-up-adobe-pdf-services) for the free
tier, how many reports it covers, and how to update the connection after an
upgrade.

## Expense Categories

Use the **Expense Categories** screen to maintain the categories available to
Expense Report users.

Administrators can:

- Add Expense Categories.
- Assign the display order used by the application.
- Review existing categories.
- Remove categories when they are no longer required.

Expense Categories should be maintained through the Expense Report
Administration application rather than by directly editing SharePoint.

## Department Approvers

Use the **Department Approvers** screen to maintain the approvers responsible
for Department Approval.

Administrators can:

- Add Department Approvers.
- Associate approvers with the appropriate department.
- Enable or disable approvers.
- Remove approvers when they are no longer required.

An approver can be made inactive when they should temporarily stop receiving
new Expense Report approvals. Disabling the approver preserves the
configuration so the person can be enabled again later without being deleted
and re-added.

Changing an approver's enabled status affects the approvers available to new
approval processing. It does not necessarily repair an approval workflow that
is already stalled. Correct the approver configuration first and then use
**Restart Approvals** when necessary.

Approval processing reads up to 50 enabled Department Approvers for each
department. Additional enabled approvers for the same department are not
included in the approval request.

## Finance Approvers

Use the **Finance Approvers** screen to maintain the approvers responsible for
Finance Approval.

Administrators can:

- Add Finance Approvers.
- Enable or disable Finance Approvers.
- Remove Finance Approvers when they are no longer required.

Finance Approvers can also be temporarily disabled without being deleted and
re-added.

Expense Report prevents employees from approving their own Expense Reports.
Organizations should maintain enough enabled Finance Approvers to ensure that
at least one eligible Finance Approver is available when a Finance Approver
submits an Expense Report.

If no eligible Finance Approver is available, Expense Report records the
condition in Recent Activity and the report requires administrative attention.

Approval processing reads up to 50 enabled Finance Approvers. Additional
enabled Finance Approvers are not included in the approval request.

## Expense Report Review

Expense Report provides different review experiences depending on the user's
role.

### Manager Dashboard

Department Approvers use the **Manager Dashboard** in the Expense Report
application.

The Manager Dashboard shows Expense Reports for which the approver has approval
authority.

The dashboard uses data from the **Expense Report Submissions** list.

This view supports the Department Approver's operational approval
responsibilities and is separate from the authoritative Expense Report records
used for administration and final reporting.

### Expense Reports Screen

Expense Report Administrators use the **Expense Reports** screen in the Expense
Report Administration application.

This screen displays the authoritative Expense Report records created after
submission processing.

Administrators can review Expense Report information and open the generated
Expense Report PDF.

If the optional add-on is deployed and validated, the merged report and
receipt PDF is written to the root of Shared Documents.

The Expense Reports screen is intended for administrative review and
monitoring. Administrators should not directly edit authoritative Expense
Report data as part of normal administration.

### Report History in the Apps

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
an Adobe PDF Services account. See
[Step 7A in INSTALL.md](INSTALL.md#step-7a-install-the-pdf-merge-add-on-recommended).

## Troubleshooting

When an Expense Report process does not complete as expected:

1. Review the **Status** page and Recent Activity.
2. Identify any warning, error, approver, or connection condition associated
   with the affected Expense Report.
3. Correct the underlying configuration or service issue.
4. Review Power Automate run history when additional workflow detail is
   required.
5. Use **Restart Approvals** when an existing approval workflow must be
   restarted.

Direct SharePoint access should generally be limited to troubleshooting,
recovery, or repair when the applications and normal administrative tools do
not provide the information required.

For current FAQs, Known Problems, troubleshooting guidance, bug reporting, and
enhancement requests, visit
[Virtual Edge Tech](https://virtualedgetech.com/).

## Related Documentation

- [README.md](README.md) - Product overview, requirements, and support
- [INSTALL.md](INSTALL.md) - Installation and validation procedures
- [ARCHITECTURE.md](ARCHITECTURE.md) - High-level solution and operational architecture
- [SHAREPOINT.md](SHAREPOINT.md) - SharePoint data model and access behavior
- [FLOWS.md](FLOWS.md) - Power Automate flow inventory and troubleshooting

