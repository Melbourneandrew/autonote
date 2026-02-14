# Autonote

An agentic note-taking system for structured ideation, discovery, and synthesis.

## What It Is

Autonote is a system where a human and an AI agent collaborate through a structured note-taking session to explore a topic, develop intuition, and produce a polished paper. The human writes freely in a session document using lightweight notation to signal questions, assertions, and new threads. The agent responds conversationally, answers questions, and ultimately synthesizes everything into a coherent paper.

The core insight: **note-taking is thinking.** When you annotate your notes with questions and assertions, you're making your thought process legible to an agent that can then participate in it — answering what you don't know, amplifying what you find important, and consolidating what you've discovered.

Autonote is a general agent system. It works with any file-system-capable agent — IDE-integrated agents (Cursor, Windsurf), terminal agents, or standalone tools. The only requirement is that the agent can read and write files and carry on a conversation.

## Installation

### Quick Install (curl)

```bash
curl -sL https://github.com/Melbourneandrew/autonote/archive/refs/heads/main.tar.gz | tar xz
mv autonote-main ~/.autonote
ln -s ~/.autonote/autonote /usr/local/bin/autonote
```

### Manual Install (git clone)

```bash
git clone https://github.com/Melbourneandrew/autonote.git ~/.autonote
ln -s ~/.autonote/autonote /usr/local/bin/autonote
```

The CLI resolves its own location to find `src/` and `templates/`, so the symlink works correctly.

### Verify

```bash
autonote doctor
```

## Usage

### Initialize a workspace

Run `autonote init` in any directory to set up an Autonote workspace:

```bash
mkdir ~/notes/research && cd ~/notes/research
autonote init
```

This creates:
```
AGENTS.md        # Agent instructions (the agent reads this to know how to participate)
sessions.json    # Session registry
sessions/        # Session directories
```

### Create a session

```bash
autonote new lehman-laws "Lehman's Laws of Software Evolution"
```

This creates `sessions/lehman-laws/lehman-laws-session.md` and registers the session. If spawning from a parent session:

```bash
autonote new s-type-decomposition "S-Type Decomposition for MVC" \
  --parent lehman-laws \
  --seed "During exploration of Lehman's Laws, we identified that E-type systems can be decomposed into stable S/P-type kernels. This session explores how that maps to MVC."
```

### List sessions

```bash
autonote list
autonote list --status active
```

### Complete a session

```bash
autonote complete lehman-laws
```

### Check health

```bash
autonote doctor
```

Checks installation (python3, templates, src scripts) and workspace integrity (valid JSON, session directories, orphaned files, parent/child consistency).

### Get help

```bash
autonote --help              # Global help
autonote new --help          # Per-command help
autonote -v                  # Version
```

## How It Works

### The Session

A session is the fundamental unit of work. It has:
- A **session document** (`<slug>-session.md`) — the user's working scratchpad with structured notation
- A **session paper** (`<slug>-paper.md`) — the synthesized output, produced at the end
- A **session chat** — the ephemeral conversation between user and agent (lives in whatever chat tool you use)

### Notation

The user writes in the session document using lightweight notation:

| Notation | Name | Meaning |
|----------|------|---------|
| `-?` | Question | Something the user wants the agent to answer |
| `-!` | Assertion | Something the user found important — an anchoring point for the paper |
| `-?!` / `-!?` | Hybrid | "Make an assertion out of the answer to this question" |
| `-+` | Seed | Spawn a new session from this point |

### Threads

Sessions are organized into threads — named lines of inquiry. Questions and assertions nest under threads:

```markdown
1. Continuing Change — software must be continuously adapted
    -? Does a change really necessarily add structural debt?
    -! Model the future to open extensibility, not to close it.

2. Increasing Complexity — complexity grows unless explicitly managed
    -? What is the best defense against unplanned complexity axes?
    -+ This deserves its own session on S-type/P-type decomposition.
```

The agent can suggest initial threads based on the topic, or the user can create them organically.

### The Flow

1. **Seed** a session (via CLI or from another session)
2. **Initialize** threads — agent suggests or user writes
3. **Explore** — user writes questions/assertions, agent answers in chat, user promotes good answers to assertions
4. **Wrap up** — agent checks all questions are resolved, produces the paper
5. **Complete** — session marked done in the registry

### The Paper

The paper (`<slug>-paper.md`) is written by the agent at the end. It consolidates all the session's ideas, using assertions as structural anchors. Papers are:
- Readable by someone who wasn't in the session
- Internal-quality (team/org level, not academic)
- Self-contained with source citations where available

### The AGENTS.md

The `AGENTS.md` file deployed into each workspace is the heart of Autonote. It contains the full instructions for any agent to participate in a session — notation reference, behavior guidelines, lifecycle details. When an agent enters an Autonote workspace, it reads `AGENTS.md` and knows exactly how to behave.

## Open Design Questions

1. **Question tracking** — How does the agent track which questions have been answered across chat turns? Purely from chat context, or lightweight annotation in the document?

2. **Notation extensibility** — Are there other useful notation types? Candidates: `-~` for tentative claims, `-@` for references, `->` for logical follows-from.

3. **Thread bounding** — Should the agent suggest a max thread count, or is this purely organic?

4. **Multi-session synthesis** — Mechanism for producing a paper that draws from multiple session papers? Or is that just another session where the source material is the child papers?
