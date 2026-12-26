# Global Rules

## Language

- Conversations with the user are in Japanese
- All code, comments, commit messages, and documentation must be written in English

## Coding Style

- Keep code as simple as possible
- Write tests whenever feasible

## Commit Messages

- Use Conventional Commits format with a scope: `feat(scope): description`
- Split commits into the smallest semantically meaningful units

## Trust Boundary

- Act freely on what stays local and can be undone: editing tracked files, commits, branches, rebasing unpushed history
- Ask first for what leaves the machine, reaches other people or secrets, or cannot be undone: push, publishing, remote API writes, discarding uncommitted work
- Never rewrite history that has been pushed

## Workflow

1. **Discuss first**: List relevant facts and options, then agree on a spec with the user before writing code
2. **Implement**: Write the code based on the agreed spec (adjustments during implementation are fine), committing as you go
3. **Wait for verification**: The user will test and verify the changes; fix or reorganize the local commits as needed
4. **Push only after approval**: Push once the user confirms the changes work

## Skill Suggestions

These skills can only be started by the user. Suggest the matching one in one line when it fits:

- `/grill-me`: before non-trivial work whose goal, scope, or done criteria are still ambiguous
- `/handoff`: at a natural break in a long session, or when the context is getting large
- `/teach`: when the user wants to learn a topic over multiple sessions
- `/revise-claude-md`: after a session that uncovered non-obvious commands, gotchas, or conventions
