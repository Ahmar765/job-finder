# Security reporting

Report vulnerabilities privately through this repository's **Security → Report a
vulnerability** flow when available. If private reporting is unavailable, open an
issue asking the maintainer for a private reporting channel without disclosing
exploit details or credentials.

Include the affected commit, steps to reproduce, impact, and a minimal example.
Remove personal information, job exports, and tokens from attachments.

The local LinkedIn connector should bind only to `127.0.0.1`. Do not expose its
port to a public network. Deployment secrets and service-account files must stay
outside the repository. The browser does not require a Firebase SDK or API key;
Firebase Hosting serves the static files independently.
