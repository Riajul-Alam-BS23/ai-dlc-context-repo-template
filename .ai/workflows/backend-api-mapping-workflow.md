# Backend API Mapping Workflow

Explore a backend codebase or API spec and document the APIs each module uses.

**Use it when** a backend or spec exists but module docs say "API TBD" or have no API section.
**Output:** an `## API Mapping` section in each module doc, rows in `BACKEND-INDEX.md`, and an updated API reference.

```
Backend available -> 1 Identify type -> 2 Find endpoints -> 3 Match to modules -> 4 Document shapes -> 5 Flag TBD -> 6 Update docs
```

## 1. Identify the backend

- API style: REST, GraphQL (schema file), gRPC (`.proto` files), or custom.
- Where routes or schemas are declared, and which are public or authenticated.
- Auth: how tokens are issued, which roles exist, which header carries the token.
- Existing docs: OpenAPI or Swagger, Postman, README, wiki.

## 2. Find every endpoint

Look in route files, controllers, resolvers and schema files. Record:

| Endpoint | Method | Auth | Module | Notes |
|---|---|---|---|---|
| /users/me | GET | User | Profile | |
| /admin/reports | GET | Admin | none | Backend-only, clients skip |

Mark server-to-server routes as backend-only so clients never call them.

## 3. Match endpoints to modules

For each module ask: what data does it need, and which endpoint gives it? Read the handler and its middleware for auth.
Tests often show exact request and response pairs. No endpoint but the client needs one: mark it **TBD**.

## 4. Document the shapes

For each endpoint a client uses:

````
### {n}. {Operation}
`{METHOD} {path}`, auth: {role}

Request: {JSON example}
Response: {JSON example}
Notes: pagination, filters, status values
````

Read the DTO or serializer to find the real response fields. If you cannot, mark it "verify against a live backend".

## 5. Flag TBD endpoints

```
Endpoint TBD: no route found for this feature.
Expected (confirm with the backend team): {METHOD} {path}, auth {role}
Expected response: {JSON example}
```

## 6. Update the docs

- Module docs: add `## API Mapping` with each used `api:{domain}:{slug}` ID. Never write raw URLs in module docs.
- [BACKEND-INDEX.md](../../docs/05-breakdown/backend/BACKEND-INDEX.md): one row per endpoint with its status.
- API reference (from `templates/api-reference-template.md`): auth, errors, catalog.

## Done when a developer

1. knows which endpoint serves each feature,
2. can copy the request body,
3. can define the response model from the doc,
4. knows which endpoints still need backend confirmation,
5. does not need to explore the backend themselves.

Rules for using the registry: [AGENT-RULES-BACKEND-API.md](../../docs/process/AGENT-RULES-BACKEND-API.md).
