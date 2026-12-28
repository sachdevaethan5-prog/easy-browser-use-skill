# Easy Edge Browser Use

Let your coding agent work in the Microsoft Edge you already have open, on the sites you are signed in to.

This is the Edge edition of [Easy Browser Use](https://github.com/LeeorNahum/easy-browser-use-skill) by **[Leeor Nahum](https://github.com/LeeorNahum)**. He wrote the original, and the best ideas in here are his. **If you use Chrome, get his**, which is a full program and does more.

The agent can read and do anything on those sites that you can, and nothing in the skill makes it ask before it sends, buys or deletes. The skill is two Markdown files and three small scripts. They answer Edge's remote debugging prompt, tell your Edge profiles apart, and open the agent's tabs out of your sight. Read [SKILL.md](SKILL.md) first.

```bash
npx skills add sachdevaethan5-prog/easy-edge-browser-use-skill
```

That needs Node 22.20 and Edge 144, or later. If it asks, pick your agent. Then type `/easy-edge-browser-use` in Claude Code, or `$easy-edge-browser-use` in Codex, and ask it to set up your Edge. After [setup](#setup), start a new session and ask for what you want done in the browser.

GitHub only lets you set the picture for a repo's link in its settings, signed in. In [this run](examples/link-card), from before the hidden window, the agent did that in a background tab:

![The agent's steps: open the repo's settings in a background tab, choose Upload an image, give it card.png. Under them, GitHub's Social preview setting with the new Research Rounds picture in it.](.github/link-card.png)

## Setup

The agent can do the first step. You do the second.

1. Add Google's [chrome-devtools-mcp](https://github.com/ChromeDevTools/chrome-devtools-mcp) to your agent, pointed at your Edge profile. [Setup](references/setup.md) has the commands for Claude Code and Codex.
2. Open `edge://inspect/#remote-debugging` in Edge and allow remote debugging.

## How it works

1. The browser server connects to the Edge you have open, with your sign-ins.
2. Edge asks whether to allow remote debugging. By default the agent runs a script first that clicks Allow on that one new prompt, then stops.
3. A second script lists your Edge profiles and which tabs are in each, so the agent works in the right one.
4. The agent opens its own tab in a window you don't see, in the profile the task needs, or finds the one you mean by its title and address.
5. It reads the page, clicks, fills in fields and uploads files without touching your mouse or keyboard.
6. It reads the page again to check that it worked, and closes the tab it opened.

## Know this first

- Tell your agent what it has to ask you about first, such as sending, buying and deleting.
- If Edge has filled in a login, the agent presses Sign in without asking.
- The remote debugging prompt is how Edge asks for your permission. The script can't tell which program is asking, so clicking Allow yourself is safer. To do that, tell the agent not to run the script.
- While remote debugging is on, any program on your PC can ask Edge to let it connect.
- What the agent reads on a page goes to the model it runs on.
- Google's server [sends usage statistics to Google](https://github.com/ChromeDevTools/chrome-devtools-mcp#usage-statistics) unless you add `--no-usage-statistics` to the setup command.
- The agent's window can flash for a moment as it opens. Windows a site opens by itself, such as a sign-in popup, stay visible.
- It was called `easy-browser-use` until version 1.2.0. If you installed it under that name, run `npx skills remove easy-browser-use`, or delete the old folder if you cloned it.
- It can't use Edge's own windows, such as the print and save dialogs.
- It reaches every Edge profile that has a window open, including one that is signed in as someone else. The agent picks the profile that fits the task, and asks if two fit.
- It was run in Claude Code on Windows 11. For public pages, your agent's normal web search is simpler.

## Install by hand, update, remove

`npx skills` installs into the current project, or for all your projects with `-g`. It sends [anonymous usage data](https://github.com/vercel-labs/skills/blob/main/docs/troubleshooting.md#telemetry). Run these in the same project, or add `-g` here too:

```bash
npx skills update easy-edge-browser-use
npx skills remove easy-edge-browser-use
```

Or clone it, then use `git pull` to update and delete the folder to remove it:

```bash
git clone https://github.com/sachdevaethan5-prog/easy-edge-browser-use-skill "$HOME/.claude/skills/easy-edge-browser-use"
```

For Codex the folder is `$HOME/.agents/skills/easy-edge-browser-use`. To remove the browser server too, run `claude mcp remove chrome-devtools` or `codex mcp remove chrome-devtools`, and turn remote debugging off in Edge.

## What's in the repo

- [SKILL.md](SKILL.md): how the agent finds tabs, clicks, uploads and checks its work
- [references/setup.md](references/setup.md): setup for Edge
- [scripts/allow-edge-debugging.ps1](scripts/allow-edge-debugging.ps1): the script that clicks Allow
- [scripts/edge-profiles.ps1](scripts/edge-profiles.ps1): the script that lists each profile and its tabs
- [scripts/open-agent-tab.ps1](scripts/open-agent-tab.ps1): the script that opens a tab for the agent out of your sight
- [examples/](examples/link-card): the run above

## Credit and license

[Leeor Nahum](https://github.com/LeeorNahum) wrote the original [Easy Browser Use](https://github.com/LeeorNahum/easy-browser-use-skill). The base text of SKILL.md and the idea of a script that answers the debugging prompt come from his earlier versions. These parts come from his 4.0.0, rebuilt or reworded for Edge:

- the agent's own window that you never see
- choosing a profile for each tab, and starting one that is closed
- the advice on hover menus, videos, downloads, sign-in codes, closing tabs and checking before repeating a step

His repo has no license, so this one doesn't have one either. Ask him before you copy it into something else or publish it again.
