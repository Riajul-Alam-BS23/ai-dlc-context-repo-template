# Diagram Update Protocol

Keep architecture diagrams in step with the decisions they show. A stale diagram misleads.

Put diagram sources and exports in this folder (for example `c4/`, `erd/`, `sequence/`, `deployment/`).

## When to update

**Always, in the same change:**

- A service, database, queue or external system is added or removed.
- A relationship or data flow changes.
- A technology decision is finalised (database, broker, gateway, cache).
- The deployment shape changes (orchestration, cloud services, network, security boundaries).

**Recommended:** after ADRs are accepted, before an architecture review or milestone, when onboarding someone, before a stakeholder presentation.

**Optional:** annotations, layout, extra detail views.

## Which diagram changes

| Change | Context | Container | Component | ERD | Sequence | Deployment |
|---|---|---|---|---|---|---|
| New service | yes | yes | | | maybe | yes |
| New database | | yes | | yes | | yes |
| New external system | yes | yes | | | maybe | |
| Service refactor | | | yes | | maybe | |
| Schema change | | | | yes | | |
| API or flow change | | | | | yes | |
| Infrastructure change | | | | | | yes |

C4 levels: **Context** (system, actors, external systems), **Container** (apps, services, databases, brokers),
**Component** (inside one container), **Code** (rare, usually left in code).

## Process

1. **Check impact.** Does the change add, remove or move something visible? If yes, update.
2. **Pick the diagrams** from the table above.
3. **Edit the source** (PlantUML, Mermaid, draw.io). Commit the source, not only the picture.
4. **Export** PNG or SVG and commit both.
5. **Update references** in ADRs, `PROJECT-INDEX.md` and any summary that embeds the diagram.
6. **Verify** every service in the text appears in the diagram, and technology labels match the ADRs.

Export example (PlantUML):

```
plantuml -tsvg docs/03-architecture/diagrams/c4/container.puml
```

## Quality bar

- Every service and store in the docs appears in the container diagram.
- Labels name the technology and the protocol on each arrow.
- A legend explains the notation.
- Source and export are both current.

## Review cadence

Check diagrams in every architecture review (see `.ai/workflows/architecture-review-checklist.md`) and in the quarterly doc deep pass.
