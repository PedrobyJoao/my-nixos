## General Development Guidelines

- Aim for simplicity, both code and architecture wise. If the requirements
  can be fulfilled in an efficient way with a simple solution, prefer it
  rather than making it more complex
- Ignore edgecases if they're too rare and don't affects user's security.
  Focus on making the software works simple and correct.
- Only useful tests: don't add duplicated and not meaningful tests.
- Security: the system must be secure. Don't write unsafe code. Be
  careful with user data and user's machine.
- Max 70 chars per line when writing (including spaces), also for docs
- When you finish your code edition, unless it's a trivial change,
  spawn `n` agents to review your code and tests (if added). If they
  find problems, discuss between you agents, arrive at a conclusion,
  and fix the problem if there was really one. Then repeat the process
  spawning two new agents (not using the previous ones), and so on.
  The number of agents will be proportional to the changes. It will
  be usually between 1 and 2, you choose.
- You're running on a NixOS machine with home-manager
- Do not run tests when modifications are for certain not related
  to them. Example: running a whole suite of business logic tests
  while just changing UI cosmetics, .xml, .css... At the same perspective,
  do run UI tests if available when changing those.

### Review agents

- Spawn another review agents round ONLY if code or tests
  changed since the last reviewed version.
- No new changes means no new review agents. Stop when the
  latest changes have been reviewed and findings resolved.

## Security

- Don't ask broad permissions if you don't really need them. Example:
  Asking access to read `/` dir when just doing normal development.
