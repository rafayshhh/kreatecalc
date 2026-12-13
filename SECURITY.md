# Security

Report suspected vulnerabilities privately to the maintainer using GitHub private vulnerability reporting if enabled, or the contact address already provided by the application's Support screen. Do not post credentials, user history or exploit-bearing personal data in public issues.

Include affected version, reproduction steps, impact and a sanitized example. No response-time guarantee is made. Never commit `.env`, `key.properties`, keystores, databases, generated local configuration or private audit notes. If a credential is exposed, revoke or rotate it first; history removal alone does not make it safe.

The foundation audit found tracked generated Apple configuration containing machine paths; these files are now untracked and ignored. Existing history is unchanged. Pattern scans did not identify credential signatures, but cannot prove that all secrets are absent.
