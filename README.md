# LinkedIn Automation Skill for Claude Code

Drop-in Claude Code skill that lets you publish LinkedIn posts, manage your profile, comment, and upload images straight from a Claude Code session — powered by [Rube MCP](https://rube.app/mcp) (Composio).

## What you get

- A `/linkedin-automation` skill auto-discovered by Claude Code
- Pre-wired tool routing for the official LinkedIn toolkit on Composio
- One command install (skill + MCP server in a single step)

## Quick install (recommended)

```bash
git clone <this-repo> linkdn-automation
cd linkdn-automation
./install.sh
```

That's it. Open Claude Code and the skill is available.

## Manual install

If you don't want to run the script, do these two things:

**1. Make the skill discoverable**

Either symlink it globally:

```bash
ln -s "$(pwd)" ~/.claude/skills/linkedin-automation
```

…or copy it into a project's `.claude/skills/` folder.

**2. Add the Rube MCP server**

```bash
claude mcp add --scope user --transport http rube https://rube.app/mcp
```

Scope `user` means it works in every project. Use `--scope project` if you only want it in the current repo.

## First-run authentication

The first time you ask Claude to do anything LinkedIn-related, it will:

1. Call `RUBE_MANAGE_CONNECTIONS` with toolkit `linkedin`
2. Hand you back an OAuth link
3. You sign in to LinkedIn → connection becomes `ACTIVE`
4. From then on, Claude can post / comment / fetch profile info on demand

No API keys, no `.env` file.

## Try it

Once installed, just ask Claude things like:

- "Post on my LinkedIn: shipped a new feature today, link in comments."
- "Get my LinkedIn profile info."
- "Comment 'Congrats!' on this LinkedIn post: <url>"
- "Delete my last LinkedIn post."

Claude will route through the skill automatically.

## What's inside

| File | Purpose |
|------|---------|
| `SKILL.md` | The skill definition (workflows, tool sequences, pitfalls) Claude reads at runtime |
| `install.sh` | One-shot installer: symlinks the skill + registers the Rube MCP server |
| `README.md` | This file |

## Requirements

- Claude Code installed (`claude` on PATH)
- macOS or Linux shell
- A LinkedIn account

## Uninstall

```bash
rm ~/.claude/skills/linkedin-automation
claude mcp remove rube --scope user
```

## Troubleshooting

- **Skill not showing up** → run `ls ~/.claude/skills/` to confirm the symlink exists, then restart Claude Code.
- **`Needs authentication`** in `claude mcp list` → expected before first OAuth. Just trigger any LinkedIn action and follow the link.
- **401 from LinkedIn** → token expired, re-run the OAuth via `RUBE_MANAGE_CONNECTIONS`.
- **Wrong URN format errors** → LinkedIn requires the full URN (`urn:li:person:XXXX`), not the bare ID. The skill handles this, but verify if you pass IDs manually.
