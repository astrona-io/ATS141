# Get Your Machine Ready

This course is hands-on. You run every example yourself on a practice machine on your own computer, so your computer needs a few tools first. This page shows you what to install, how to check that it works, and which commands you will use every day. Plan about 20 minutes for the first setup.

## Install the tools

All practice environments start with `astrona`, the command-line tool of the Astrona platform. It creates a playground or a lab on your computer, connects you to it, grades your work and removes it again. Install `astrona` first. Then let it install the tools it needs:

```sh
astrona setup
```

The `astrona setup` command shows each step before it runs it and asks you to say yes. On Windows, it prepares WSL 2 (Windows Subsystem for Linux) and installs `astrona` inside it.

Every playground and lab in this course is a QEMU virtual machine. For these, you also need QEMU and the `oras` tool, which downloads the virtual machine image. On macOS, install both with Homebrew:

```sh
brew install qemu oras
```

On Linux, install the `qemu` and `oras` packages with your package manager, together with `xorriso` or `genisoimage`. You do not need Docker on your own computer: Docker Engine runs inside the virtual machine.

## Check your machine

Before you start your first playground, ask `astrona` to check your computer:

```sh
astrona check
```

The output lists each tool with a ✓ when it is found, or a ✗ when it is missing. The QEMU tools appear under "Optional", because only some courses need them. For this course, they must be green.

Each virtual machine asks for 2 CPUs and 2 to 4 GiB of memory. Close large programs before you start a lab on a small laptop. When you run `astrona check` with a lab, it also tells you whether that lab's memory fits.

## Start and use a playground

The easiest way to start a playground is from the course website. Sign in once, and then keep your computer connected:

```sh
astrona login
astrona connect
```

The `astrona connect` command keeps a link open between your computer and the website. When you click to start a playground on a course page, the website asks `astrona` to build it on your computer. Only a short list of lab actions can travel over this link: start, status, submit, reset, stop and remove. No shell commands or files are sent. Stop the link with Ctrl+C when you are done.

### The browser workspace

When a playground or a lab starts, `astrona` opens the browser workspace. This is a web page that `astrona` serves from your own computer, and it is where you do the hands-on work in this course.

The workspace has a few parts:

- **Task panel (left):** the task text of a lab. In a playground it stays empty, because the steps are on the course page. Use "Hide task" to give the terminal more room.
- **Terminal tab (right):** a shell on the virtual machine, already logged in as the user `student`. This user can run `docker` and `sudo`.
- **The + button:** opens a second terminal, for example to follow the logs of a container in one tab while you work in the other.
- **Status (top right):** "Connected" in green means the terminal is linked to the machine.
- **End playground:** removes the playground and everything in it.
- **All labs (bottom left):** lists every playground and lab that runs on your computer, where you can open or end each one.

Your shell keeps running when you reload or close the page. Press F6 to move the keyboard focus out of the terminal. If you close the tab by mistake, open the workspace again with `astrona ui`. The link that `astrona` gives you works only once and only for two minutes, so `astrona ui` always makes a fresh one.

### Working from your own terminal

If you prefer your own terminal, that works too. `astrona ssh` and the playground name open the same login as the terminal tab in the workspace.

## Commands you will use every day

You only need a handful of `astrona` commands. Each one takes the name of the playground or lab, or works on the only one that is running.

| Command | What it does |
| --- | --- |
| `astrona ui` | Opens the browser workspace of a running playground or lab again. |
| `astrona list` | Lists every playground and lab on this computer. |
| `astrona status` | Shows the health of a lab, how to connect to it and your last score. |
| `astrona ssh <name>` | Opens a shell on the virtual machine of a playground or lab. |
| `astrona submit --watch` | Grades your lab again and again while you work. It records nothing. |
| `astrona submit` | Grades your lab for real. This ends the attempt and removes the lab. |
| `astrona reset` | Removes a lab and builds it again from the start. |
| `astrona destroy <name>` | Removes a playground or lab and everything in it. |

A playground stays until you remove it. The last page of each module removes the playground of that module for you. A lab is removed when you submit it.

## When a start goes wrong

Most start problems have a simple cause: QEMU or `oras` is missing, a port is already in use, or the computer does not have enough free memory. Ask `astrona` to find it:

```sh
astrona doctor
```

The `astrona doctor` command checks your computer, the lab configuration and the running lab, and says what is wrong and how to fix it. It only reads; it does not change anything.

If the problem stays, write down the playground or lab name and copy the exact error message. You need both when you report the problem.

Your machine is now ready. The last page of the introduction explains how the course is written and checked, and how to report a mistake.
