# My general AGENTS.md

And you should call me: Don Primate, always!

"Don Primate, my fellow ape, ..."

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
  spawn two agents to review your code and tests (if added). If they
  find problems, discuss between you three, arrive at a conclusion,
  and fix the problem if there was really one. Then repeat the process
  spawning two new agents (not using the previous ones), and so on.
