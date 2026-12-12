# {{NAME}}

## Project
- Type: {{TYPES}} | Owner: {{OWNER}}
- Goal:
- Deliverables:
- Constraints:

## Map (01_WORKSPACE/)
- STATE.md: current state. LOG.md: history, do not read by default.
- 01_SPECS/: condensed input; _INDEX.md tracks processed files.
- 02_WORK/: {{BRANCHES}}
- 03_OUTPUT/: deliverables; _archive/ holds old versions, do not read.
{{CODE}}
## Conventions
- Deliverables: Name_vN.ext
- Standards order: project BEP, company standard, ask.
- Project-specific rules:

## Behavior
- Read 01_WORKSPACE/STATE.md before any work.
- Do not reread _00_INPUT_RAW/ unless asked or a file is new/changed. Never write there.
- Read only the specs the task needs.
- Update STATE.md after each milestone and on "chot phien".
- Ask before deleting, overwriting, renaming in bulk or pushing.
