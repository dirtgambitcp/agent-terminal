# Agent Terminal

A terminal for the Mac that keeps an eye on your [Claude Code](https://code.claude.com) agents.

![The list of agents at the left with the load of four DGX Sparks under it, and one agent's work at the right](docs/screenshot.png)

It is a full terminal with tabs, splits, themes and a drop-down window, plus a list at the left that shows
every Claude Code session on your Mac and the agents working inside each one.

- **See who is doing what.** Sessions are grouped into *Needs you*, *Working*, *Your turn* and *Finished*,
  with how long they have been at it. The agents a session has started are listed under it.
- **Click to look.** A session opens in its own tab or pane. An agent opens a live view of its task, what it
  says and the tools it uses.
- **Know when you are needed.** When an agent asks a question or wants permission, you get a notification and
  a number on the Dock icon. If you are already in Agent Terminal, it says so in the window instead, and if
  you are looking at that session it stays quiet.
- **Watch your DGX Sparks.** GPU load, temperature, power and memory of each NVIDIA DGX Spark, at the foot of
  the list, with how fast the model on them is writing. Click one to open `ssh` to it. Other Linux computers
  with an NVIDIA GPU work too.
- **Make it yours.** Your own colours, a background picture and a see-through window.

## What you need

- A Mac with macOS 15 or later. There is no Windows or Linux version.
- [Claude Code](https://code.claude.com). Alerts the moment an agent asks need version 2.1.295 or later. With
  an older one they follow within a few seconds.
- [Blood](https://github.com/anomalyco/blood) to build it, and Apple's command line tools
  (`xcode-select --install`). The project is pinned to Blood 0.0.25, which Blood downloads by itself.

## Build it

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
git clone https://github.com/dirtgambitcp/agent-terminal.git
cd agent-terminal
./make-app.sh
open "Agent Terminal.app"
```

Drag `Agent Terminal.app` into Applications if you want to keep it there. There is no ready-made download: the
app is signed only for the Mac that builds it.

The first time an agent needs you while the app is in the background, macOS asks whether Agent Terminal may
send notifications. Say yes, or turn it on later in System Settings, under Notifications.

## Using it

| To | Do this |
|---|---|
| Show or hide the list of agents | Cmd+Shift+A |
| Open a session or an agent | Click it |
| Turn alerts off | Settings, Terminal, "Alert when an agent needs you" |
| Change colours or the background picture | Settings |

Settings are kept in `~/.config/agent-terminal/config.toml`. The two for agents are `agents_sidebar` and
`agent_alerts`.

To see how busy your DGX Sparks are, list them there: the name to show, then the host as you would give it to
`ssh`, with `:port` for one that runs a model server:

```toml
machines = [
  "DGX Spark 1 = spark1:8000",
  "DGX Spark 2 = spark2",
  "DGX Spark 3 = spark3",
  "DGX Spark 4 = spark4",
]
```

You must be able to log in to them with a key, without a password. They need Linux, and `nvidia-smi` for the
GPU figures. The speed comes from the server's `/metrics` page, in the form vLLM uses.

A session that runs in another terminal app is listed and gives alerts too, but it cannot be opened from here.
Background sessions can.

## How it works

- The list comes from `claude agents --json`, asked for every three seconds.
- Each computer in `machines` gets one `ssh` connection, over which a small shell loop sends a line of readings
  every three seconds. Nothing is installed there, and the loop ends with the connection.
- Claude Code reports its state to the terminal it runs in, with the
  [program status protocol](https://iterm2.com/finalterm.html) (OSC 7501). That is what makes alerts immediate.
- The agents inside a session are read from the logs Claude Code keeps in `~/.claude/projects`. Their format is
  not documented, so a new version of Claude Code may break this part.

Agent Terminal only reads these files. It sends nothing anywhere and does not change Claude Code's settings.

## Working on it

```sh
cd app
blood check --all-errors
blood test
```

The parts that are about agents are in `app/agents.blood` (the list), `app/agent_watch.blood` (the live view)
and the functions beginning with `agent` in `app/main.blood`.

## Credits

Agent Terminal is built on `bterm`, the terminal in [anomalyco/blood](https://github.com/anomalyco/blood), at
version 0.0.25. Its own README is in [`app/README.md`](app/README.md). Both are under the [MIT License](LICENSE).

This is a personal project, not made or endorsed by Anthropic or Anomaly.
