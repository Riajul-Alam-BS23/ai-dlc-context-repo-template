# Security standards

## Access control

- Deny by default. Every endpoint needs an explicit rule. Only the health endpoints (and the API docs) are open.
- Check roles on the server, for every request. Hiding a button in the UI is not access control.
- Read the signed-in user and roles from the token through one `CurrentUser` abstraction. Check a role in the application layer
  (`currentUser.requireRole(...)`), which returns `403 FORBIDDEN`. Without a valid token the response is `401 UNAUTHENTICATED`.
- A record outside the caller's data scope is `404`, so its existence is not leaked.
- Role-restricted data (such as cost or margin) is filtered in the service layer, not the controller. Test that a user without the role
  gets no value back, not just a `403` on a separate endpoint.
- An approval cannot be done by the person who requested it. Test both cases.

## Data

- No secrets in the repository. Passwords, tokens and keys come from environment variables or a config server.
- Local database credentials in a compose file are for development only. Never reuse them elsewhere.
- Do not log personal data (email, phone, tax ids) or financial values at INFO. Log ids and references.
- Store only the data a service needs. Other services' data is referenced by ID.
- Parameterised queries only. Never build SQL by string concatenation.

## Input and output

- Validate all input at the controller boundary.
- Each lookup by ID checks the caller may see that record.
- Errors reveal no internals (see the `ProblemDetail` rule).

## Dependencies

- Keep versions current. Check the licence and maintenance status before adding a dependency.
- Never disable TLS verification or another security default to make something work.
