![Time Off Tracker: A manager's pending requests, each with a comment box and Approve and Deny buttons, and the list of who is out next.](.github/time-off-tracker.png)

# Time Off Tracker

An open source time off tracker for a company with managers and employees, with time off requests, balances for each type of leave, manager approvals and a team calendar. Use the time off tracker as it is, or ask an AI agent such as Claude Code for each change your company needs.

**[Run the time off tracker on your machine](https://elements.dev/apps/time-off-tracker)**

The app's code is open source and MIT licensed. You pay for the Elements tooling, and a free trial gets you started. Need help? Write to hello@elements.dev.

## Features

- **Time off requests.** An employee picks vacation, sick or personal leave, a first day and a last day, and adds a note. The request goes to the employee's manager.
- **Balances.** Each employee sees the days left in vacation, sick and personal leave, with the days used and the days still pending.
- **Approvals.** A manager approves or denies each pending request. A comment is required to deny, and the manager sees who else on the team is out on the same days.
- **Team calendar.** A manager sees a month calendar of the team's time off, with a color for each type of leave and stripes on pending requests. The calendar changes on screen when a request is sent or decided.
- **Email notifications.** The manager gets an email when a request comes in. The employee gets an email when the manager decides.
- **Calendar feeds.** Each person has a private link that adds their time off to a calendar app. A manager's link shows the team's approved time off.

## Elements

You continue building the time off tracker with your own AI agent and the Elements tooling.

Elements is a build server, full stack framework, Postgres database and deployment, engineered as one system. This time off tracker is built with these parts of Elements:

- **Sign-in and sessions.** Employee and manager accounts, and the check that keeps an employee out of the approvals page and the team calendar.
- **Channels.** A channel tells each open approvals page, team calendar and my time off page when a request is sent, decided or cancelled.
- **Jobs.** A background job sends the email for each new request and each decision.
- **Email.** The request email to the manager and the decision email to the employee.
- **RPC functions.** The browser calls server functions directly to send, cancel and decide requests and to read balances.
- **Migrations.** SQL files define the tables and the sample data, and the build applies each file.

The build server checks the agent's work as the agent builds: it type checks the server and browser code, applies migrations and reports each error to the agent. A security mistake, such as calling a server-only function from the browser, is a compile error. The agent reads the report and fixes its own mistakes before it tells you a feature is done. The same checks run on every feature you ask for next.
