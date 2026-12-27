# Spec Delta

## Purpose

Takes secrets out of a command line before it is stored, so that none can reach a summary, an export or a language model.

## ADDED Requirements

### Requirement: Redaction before storage
griot SHALL redact a command before it writes it anywhere. The rest of the command SHALL stay readable.

#### Scenario: Secret in a command
- **WHEN** `curl -H "Authorization: Bearer abc123" https://api.example.com` is recorded
- **THEN** the database holds the command with `abc123` replaced, and no file of griot's holds `abc123`

### Requirement: Named secrets
griot SHALL redact the value of an assignment, a flag or an authorization header when its name says that it is a secret: one that contains key, token, secret, password or passwd, in any case, and the schemes `Bearer`, `Basic` and `Token`.

#### Scenario: Assignment
- **WHEN** the command is `API_TOKEN=abc123 ./deploy` or `API_TOKEN="abc 123" ./deploy`
- **THEN** the whole value is redacted, and the name and `./deploy` stay

#### Scenario: Flag
- **WHEN** the command has `--password hunter2`, `--token=abc123` or `--api-key abc123`
- **THEN** the value is redacted, and the flag stays

#### Scenario: Authorization header
- **WHEN** the command has `Authorization: Basic dXNlcjpwYXNz`
- **THEN** what follows `Basic` is redacted

### Requirement: Secrets known by their form
griot SHALL redact, whatever they are called, tokens with a known prefix (`sk-`, `ghp_` and its variants, `AKIA`, `xox*-`), the user and password in a URL, and long random strings. It SHALL NOT redact an ordinary path for its length.

#### Scenario: Known prefix
- **WHEN** the command is `echo ghp_` followed by 36 letters and digits
- **THEN** the token is redacted

#### Scenario: Credentials in a URL
- **WHEN** the command is `git clone https://me:hunter2@example.com/a.git`
- **THEN** `me:hunter2` is redacted, and the host and path stay

#### Scenario: Random string
- **WHEN** a command has an argument of 40 random letters and digits
- **THEN** it is redacted

#### Scenario: Long path
- **WHEN** the command is `cat ~/.config/opencode/plugins/service-definitions/service.json`
- **THEN** it is stored as it was typed

### Requirement: Redacting again
Redacting a command that is redacted already SHALL change nothing.

#### Scenario: Second time
- **WHEN** a redacted command is redacted again
- **THEN** it is the same text
