# Setting a GitHub link card

Run on 2026-12-26 by Claude Opus 5.6 in Claude Code on Windows 11, in the owner's Edge.

GitHub has no API for the picture people see when a repo's link is posted. You have to upload it in the repo's settings, signed in. This was the last step of publishing [research-rounds](https://github.com/sachdevaethan5-prog/research-rounds-skill), after the owner had seen the picture and said "yes publish it".

| Time (UTC) | What the agent called | What it did |
|---|---|---|
| 14:27:54 | `allow-edge-debugging.ps1` | Ready to click Allow on Edge's prompt |
| 14:27:56 | `new_page`, in the background | Opened the repo's settings in a new tab |
| 14:28:08 | `evaluate_script` | Checked which GitHub account was signed in |
| 14:28:15 | `click` | Opened the Edit menu under Social preview |
| 14:28:21 | `upload_file` | Gave the picture to "Upload an image…" |
| 14:28:24 | | Upload reported done |
| 14:28:30 | `take_screenshot` | [Checked it](settings.png) |
| 14:29:25 | `close_page` | Closed the tab |

Two calls that read the page to find the buttons are left out. The screenshot is cut to the part of the page with the picture. To see the result, paste the research-rounds link into anything that shows link previews.
