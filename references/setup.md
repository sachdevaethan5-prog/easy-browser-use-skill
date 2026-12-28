# Setup

Register the server once per machine, at user scope:

This machine uses Microsoft Edge. Register with Edge's profile folder, written with forward slashes (backslashes get stripped on Windows). Replace `<user>` with the Windows user name:

```text
claude mcp add --scope user chrome-devtools -- npx -y chrome-devtools-mcp@latest --autoConnect --userDataDir "C:/Users/<user>/AppData/Local/Microsoft/Edge/User Data"
codex mcp add chrome-devtools -- npx -y chrome-devtools-mcp@latest --autoConnect --userDataDir "C:/Users/<user>/AppData/Local/Microsoft/Edge/User Data"
```

Any other harness takes the same stdio command. For stock Chrome, drop `--userDataDir`.

In Edge, the user opens `edge://inspect/#remote-debugging` and allows remote debugging. That is the one setting. It writes `DevToolsActivePort` in the profile folder, which `--autoConnect` reads. Tested 2026-12-06: list_pages returned the user's open Edge tabs.

`--autoConnect` is what makes the server attach to the running browser. Without it the server launches a separate Chrome with a profile of its own, where every page tool still works. When the user's tabs are missing from the list, check that flag and `--userDataDir` first. One `--userDataDir` covers every profile in that folder, so profiles need no server of their own. `scripts/edge-profiles.ps1` shows which profiles have a window open.
