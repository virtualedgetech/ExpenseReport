# Expense Report Power Automate Flows

This document provides an administrator-oriented overview of the Power Automate
flows used by Expense Report.

It is intended to help administrators identify which flow to inspect when a
process fails or does not complete as expected.

This document does not describe the internal implementation of individual flow
actions, expressions, variables, or branches.

## Flow Naming

The Expense Report flows use the following naming conventions:

- **ERMAIN** - Parent processing and operational monitoring flows
- **ERCHILD** - Reusable child flows called by other Expense Report flows
- **ERAPP** - Instant flows invoked directly by the Expense Report applications
- **UTIL** - Shared utility child flows

## Flow Inventory

The 12 flows below are included in the unmanaged
`ExpenseReport_1_0_0_44.zip` base solution. The independent merge flow ships in
`ExpenseReportPDFMergeFeature_1_0_0_9.zip`.

| Flow | Type | Purpose |
|---|---|---|
| **ERMAIN - Process Expense Report Submissions** | Automated | Triggers on a new Expense Report Submission Queue item, loads the submission by its ID, and creates authoritative report and item records. |
| **ERMAIN - Process Expense Report Approvals** | Automated | Initiates approval processing by calling ERCHILD - Process Expense Report Approvals. |
| **ERCHILD - Process Expense Report Approvals** | Instant / Child | Coordinates approval processing and calls the settings and standard PDF generation child flows. |
| **ERCHILD - Get Expense Report Settings** | Instant / Child | Retrieves Expense Report configuration settings required by other flows. |
| **ERCHILD - Generate Expense Report PDF** | Instant / Child | Generates the Expense Report PDF used during approval and final processing. |
| **ERMAIN - Process Department Approval Reminders** | Scheduled | Sends 3- and 5-business-day email reminders for pending Department approvals. Runs weekdays at 11:00 UTC (6:00 a.m. Eastern Standard Time). |
| **ERMAIN - Process Approval Timeouts** | Scheduled | Checks pending Department and Finance approvals. Warns at 12 calendar days and expires a pending report at 14 calendar days into the same approval cycle. Runs daily at 10:00 UTC (5:00 a.m. Eastern Standard Time). |
| **ERMAIN - Process Expense Report Approval Restart** | Automated | Restarts approval processing when an administrator initiates a restart. |
| **ERMAIN - Generate Expense Approval Action Report** | Scheduled | Emails enabled Finance Approvers a daily summary of expired approvals, reports pending Finance approval, and Department approvals pending more than 10 days. Runs daily at 12:00 UTC (7:00 a.m. Eastern Standard Time). |
| **UTIL - Calculate Business Days** | Instant / Child | Calculates business-day aging for Department reminder processing. |
| **ERAPP - Generate Expense Attachment PDF From Photo** | Instant | Converts an image attachment into a PDF attachment. |
| **ERAPP - Generate Employee Certification PDF** | Instant | Generates the employee certification PDF associated with an Expense Report. |

## Flow Dependencies

The following relationships are shown in the reviewed dependency views:

| Calling flow | Referenced flow |
|---|---|
| ERMAIN - Process Expense Report Approvals | ERCHILD - Process Expense Report Approvals |
| ERCHILD - Process Expense Report Approvals | ERCHILD - Generate Expense Report PDF |
| ERMAIN - Process Expense Report Approval Restart | ERCHILD - Process Expense Report Approvals |
| ERCHILD - Process Expense Report Approvals | ERCHILD - Get Expense Report Settings |
| ERCHILD - Generate Expense Report PDF | ERCHILD - Get Expense Report Settings |
| ERMAIN - Process Department Approval Reminders | UTIL - Calculate Business Days |

The dependency table helps identify child flows to check during import and
activation. Verify connection references and child-flow calls in the target
environment.

## Troubleshooting by Processing Stage

### Submission Processing

If a submission exists but no authoritative Expense Report is created, review:

**ERMAIN - Process Expense Report Submissions**

Check that:

- The submission header and all expected line items exist.
- The queue item exists on the target site and its **Expense Report Submission
  ID** is the header ID, rather than the queue item's own ID.
- The queue-triggered flow ran and loaded the header using
  `ExpenseReportSubmissionID`. If the queue item is missing, check the app's
  save error before retrying so a partial submission is not duplicated.
- SharePoint and attachment-processing actions completed.
- The authoritative Expense Report and Expense Report Item records were created.

### Approval Start

If an authoritative Expense Report exists but approval did not start, review:

**ERMAIN - Process Expense Report Approvals**

Check that:

- The Expense Report reached the expected status.
- Required approver information was available.
- Expense Report settings could be retrieved.
- Any related child-flow run completed.

### Approval Processing

If approval processing started but did not complete, review:

**ERCHILD - Process Expense Report Approvals**

Check that:

- The parent flow completed far enough to call the child flow.
- An eligible approver was available.
- The Expense Report was in the expected status.
- Approval or notification actions completed.

Recoverable approval conditions can also appear in the Administration
application's **Recent Activity** log.

### Expense Report Settings

If a flow cannot retrieve configuration, review:

**ERCHILD - Get Expense Report Settings**

Check that:

- The Expense Report Settings list exists.
- Required settings are present.
- The flow connection can read the list.

### PDF Generation

If the Expense Report PDF is not created, review:

**ERCHILD - Generate Expense Report PDF**

Check that:

- The authoritative Expense Report and item data exists.
- Required source data and attachments are available.
- The settings child flow completed.
- Conversion completed and the generated PDF opens correctly.

### PDF Merge

The optional add-on contains **ERMAIN - Merge Receipts for Approved Expense
Reports**. It triggers on a newly created `.approved` file in Shared
Documents. It first deletes that marker, then loads the report PDF from
`Shared Documents/Source Files`,
looks for receipt files whose names start with `<report number>-` in that
folder, and writes `<report number>.pdf` to the library root. If the report
has no receipt files, it copies the report PDF to the library root without
calling Adobe, so no Document Transaction is used. A resubmitted run
continues even though its marker is already gone.

**ERCHILD - Process Expense Report Approvals** creates the
`<report number>.approved` marker only when **Merge Receipts into Final PDF**
is Yes and Finance approves the report. Rejected reports and opted-out
organizations get no marker, so the add-on makes no Adobe call for them.
**ERMAIN - Process Expense Report Submissions** names receipt files
`<report number>-<receipt file name>`, which is the prefix the add-on matches.

The employee app limits each report to 19 expense lines. That keeps a merged
PDF within Adobe's 20-file Combine PDF limit: up to 19 receipts plus the
report. Submission processing and PDF generation read up to 50 lines, which
leaves headroom above the app limit.

For add-on testing, verify the target site, source filenames, premium Adobe
connection, U.S. processing or Europe retry, and contents of the merged PDF.

If the U.S. region fails, the add-on records a **PDF Merge Retry** warning
and tries Europe. If both regions fail, it records a **PDF Merge Failed**
error and the run ends as Failed. Both events appear in the Administration
application's **Recent Activity** log.

### Approval Action Report

Review **ERMAIN - Generate Expense Approval Action Report** if Finance does not
receive the daily summary. Check that at least one Finance Approver is enabled
and has an email address, and that the Office 365 Outlook connection is valid.

### Department Approval Reminders

Review **ERMAIN - Process Department Approval Reminders** if a reminder is missing.
Verify the weekday schedule at 11:00 UTC, pending Department status, current
approver email addresses, Department approval link, and successful call to
**UTIL - Calculate Business Days**. The flow sends email at 3 and 5 business
days and records reminder activity in the event list. Check the run history
and Recent Activity.

### Approval Timeouts

Review **ERMAIN - Process Approval Timeouts** when a timeout warning or timeout
status is missing. Verify its schedule, the current approval-cycle start date,
and the pending status. Department and Finance share the same 14-calendar-day
window. Finance has the time remaining when Department approves the report.
The 12-day branch records a warning, and the 14-day branch updates both the
authoritative report and employee submission to **Approval Expired**, then
records an Error event. Check both writes and the event in run history. An
authorized Finance manager can use **Restart Approvals** to begin a new cycle
and reset the start date.

### Approval Restart

If an administrator initiates an approval restart and it does not complete,
review:

**ERMAIN - Process Expense Report Approval Restart**

Check that:

- An expired report appears in the restart gallery.
- The Finance manager can create a restart request under their normal permissions.
- The replacement approval link is usable.
- The Expense Report is in the expected state.
- Any related approval child flow completed.
- The Expense Report entered the expected approval stage.

### Image-to-PDF Conversion

If an image receipt is not converted to PDF, review:

**ERAPP - Generate Expense Attachment PDF From Photo**

Check that:

- The application successfully supplied the image.
- File-conversion actions completed.
- The resulting PDF attachment was created.

### Employee Certification PDF

If the employee certification PDF is not created, review:

**ERAPP - Generate Employee Certification PDF**

Check that:

- The application successfully invoked the flow.
- Required Expense Report and employee information was supplied.
- PDF-generation and SharePoint actions completed.

## Parent and Child Flow Troubleshooting

Some Expense Report flows call child flows.

When a main flow fails after calling a child flow, review both the parent and
child-flow runs associated with the same Expense Report.

Identify the first failed action rather than relying only on the final flow
error.

## Post-Import Flow Validation

After importing the ExpenseReport solution, confirm that all flows are
enabled and started successfully.

If solution import reports warnings related to connections or connection
references, inspect the affected flows before making the application available
for production use.

A flow may import successfully but remain disabled or fail to start until its
connection issue is resolved.

Validate that every SharePoint action uses the intended connection reference,
that the reference maps to a usable destination connection, and that the account
enabling the flow can use that connection. Investigate duplicate references or
existing solution layers if a flow imports with invalid SharePoint connections.

To isolate an import problem, test a package containing the parent flows and
their required dependencies in a clean environment. Compare connection
references and included components with the failing package before rebuilding
individual flows. A successful clean import does not rule out a binding or
solution-layer issue in an existing destination environment.

For release validation, include required child flows, utility flows, connection
references, and other dependencies. Verify child-flow activation and calls,
then run an Expense Report through submission, PDF generation, and approval. Verify reminder, timeout, and restart behavior. Test PDF merge separately only in environments where the add-on is installed.
Successful import alone does not prove successful execution.

## Support

For current FAQs, Known Problems, troubleshooting guidance, bug reporting, and
enhancement requests, visit
[Virtual Edge Tech](https://virtualedgetech.com/).

When reporting a problem, include the Expense Report version, affected flow
name, approximate time of the failure, Expense Report number or Submission ID
when available, and relevant Power Automate run information.

## Related Documentation

- [README.md](README.md) - Product overview, requirements, and support
- [INSTALL.md](INSTALL.md) - Installation and validation procedures
- [ADMINISTRATION.md](ADMINISTRATION.md) - Configuration and ongoing administration
- [ARCHITECTURE.md](ARCHITECTURE.md) - High-level solution and operational architecture
- [SHAREPOINT.md](SHAREPOINT.md) - SharePoint data model and access behavior
