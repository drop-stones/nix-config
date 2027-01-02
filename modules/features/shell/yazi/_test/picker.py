"""Press the picker's keys in a yazi on a pseudo-terminal and read its screen."""

import fcntl
import os
import pty
import re
import select
import shutil
import struct
import subprocess
import tempfile
import termios
import time
from pathlib import Path

import pyte

LINES = 30
DOWN, UP, ENTER, CTRL_C = "\x1b[B", "\x1b[A", "\r", "\x03"

home = Path(tempfile.mkdtemp()).resolve()
work = home / "work"
opened = home / "opened"


def setup():
    for name, text in {
        "alpha/beta.txt": "one\ntwo\nneedle here\n",
        "beta/other.txt": "needle there\n",
        "it's odd/a b.txt": "odd\n",
        "gamma/long_name.txt": "gamma\n",
    }.items():
        path = work / name
        path.parent.mkdir(parents=True)
        path.write_text(text)

    editor = home / "editor"
    editor.write_text(f'#!/bin/sh\necho "$@" > {opened}\n')
    editor.chmod(0o755)

    os.environ.update(
        HOME=str(home),
        XDG_STATE_HOME=str(home / "state"),
        EDITOR=str(editor),
        SHELL="/bin/sh",
        TERM="xterm-256color",
    )
    (home / "ghq/host/me/repo").mkdir(parents=True)
    # The most used first: the exact name `ghq` is the least used
    for count, name in (
        (8, "ghq/host/me/repo"),
        (4, "ghq/host/me"),
        (2, "ghq/host"),
        (1, "ghq"),
    ):
        for _ in range(count):
            subprocess.run(["zoxide", "add", home / name], check=True)


def custom_config(init, keys):
    """A copy of the configuration with another init.lua and more keys."""
    config = Path(tempfile.mkdtemp()) / "yazi"
    shutil.copytree(os.environ["YAZI_CONFIG_HOME"], config)
    for path in [config, *config.rglob("*")]:
        path.chmod(0o755)
    (config / "init.lua").write_text(init)
    with (config / "keymap.toml").open("a") as file:
        for on, run in keys.items():
            file.write(f'\n[[mgr.prepend_keymap]]\non = "{on}"\nrun = "{run}"\n')
    return config


class Yazi:
    def __init__(self, columns=130, config=None):
        self.screen = pyte.Screen(columns, LINES)
        self.stream = pyte.ByteStream(self.screen)
        self.raw = b""
        pid, self.fd = pty.fork()
        if pid == 0:
            time.sleep(0.2)  # until the window size is set
            os.chdir(work)
            if config:
                os.environ["YAZI_CONFIG_HOME"] = str(config)
            os.execvp("yazi", ["yazi"])
        fcntl.ioctl(self.fd, termios.TIOCSWINSZ, struct.pack("HHHH", LINES, columns, 0, 0))
        self.wait("NOR")

    def read(self, seconds):
        end = time.time() + seconds
        while time.time() < end:
            if not select.select([self.fd], [], [], 0.02)[0]:
                continue
            data = os.read(self.fd, 1 << 20)
            self.raw += data
            # Answer what yazi asks the terminal at startup
            if b"\x1b[c" in data or b"\x1b[0c" in data:
                os.write(self.fd, b"\x1b[?6c")
            # pyte prints the sequences it does not know
            data = re.sub(rb"\x1b[P_\]].*?(\x1b\\|\x07)", b"", data, flags=re.S)
            data = re.sub(rb"\x1b\[[<>=?][0-9;]*[a-zA-Z]", b"", data)
            self.stream.feed(data)

    def text(self):
        return "\n".join(self.screen.display)

    def press(self, *keys):
        self.raw = b""
        for key in keys:
            os.write(self.fd, key.encode())
            self.read(0.3)

    def selected(self, text):
        """Wait until this is the selected item, whose line starts with `> <icon>`."""
        end = time.time() + 20
        while time.time() < end:
            self.read(0.1)
            if re.search(rf"│> (\S\s+)?{re.escape(text)} *│", self.text()):
                return
        raise AssertionError(f"expected {text} to be selected on:\n{self.text()}")

    def wait(self, *texts, gone=()):
        end = time.time() + 20
        while time.time() < end:
            self.read(0.1)
            if all(t in self.text() for t in texts) and not any(t in self.text() for t in gone):
                return
        raise AssertionError(f"expected {texts} without {gone} on:\n{self.text()}")


def test_files():
    yazi = Yazi()
    yazi.press("z", "beta")
    # beta.txt is listed before other.txt, whose directory matches
    yazi.wait("Files", "> beta", "1 / 2", "needle here")
    yazi.selected("alpha/beta.txt")
    yazi.press(DOWN)
    yazi.wait("2 / 2", "needle there")
    yazi.selected("beta/other.txt")
    # Leaving insert mode to move would make the cursor blink as a block
    assert b"\x1b[2 q" not in yazi.raw, "the input left insert mode"
    yazi.press(UP, ENTER)
    yazi.wait("work/alpha", "beta.txt", gone=["Results"])


def test_odd_name():
    yazi = Yazi()
    yazi.press("z", "odd", ENTER)
    yazi.wait("work/it's odd", "a b.txt", gone=["Results"])


def test_exact_directory_first():
    yazi = Yazi()
    yazi.press("Z")
    yazi.wait("Zoxide", "1 / 4")
    yazi.selected("~/ghq/host/me/repo")
    yazi.press("ghq")
    yazi.selected("~/ghq")


def test_keys_in_one_go():
    yazi = Yazi()
    yazi.press("Zrepo" + ENTER)
    yazi.wait("~/ghq/host/me/repo", gone=["Results"])


def test_text():
    yazi = Yazi()
    yazi.press("S", "needle here")
    yazi.wait("Text", "1 / 1")
    yazi.selected("alpha/beta.txt:3:needle here")
    yazi.press(ENTER)
    end = time.time() + 20
    while not opened.exists() and time.time() < end:
        yazi.read(0.1)
    assert opened.read_text() == "+3 alpha/beta.txt\n"


def test_fuzzy_last():
    yazi = Yazi()
    yazi.press("z", "gmln")
    yazi.wait("1 / 1")
    yazi.selected("gamma/long_name.txt")


def test_narrow():
    yazi = Yazi(columns=90)
    yazi.press("z", "beta")
    yazi.wait("needle here")
    rows = yazi.screen.display
    results = next(i for i, row in enumerate(rows) if "Results" in row)
    preview = next(i for i, row in enumerate(rows) if "needle here" in row)
    assert preview > results + 5, f"the preview is not under the list:\n{yazi.text()}"


def test_arrows_elsewhere():
    """The picker's arrow keys are gone when it closes."""
    yazi = Yazi()
    yazi.press("z", CTRL_C, ";", "true", ENTER, ";", UP)
    yazi.wait("Shell", "true")


def test_background_task():
    """Keys go to the popup, not to the files, while a task reports progress."""
    yazi = Yazi()
    for _ in range(3):
        yazi.press(";", "sleep 1", ENTER)
    yazi.press("z")
    for _ in range(12):
        yazi.press("d")
    yazi.wait("> dddddddddddd", "0 / 0")


def test_custom_source():
    picked = home / "picked"
    config = custom_config(
        f"""
        require("picker"):setup {{
            width = 0.5,
            sources = {{
                files = {{ finder = "echo only.txt" }},
                colors = {{
                    finder = "printf 'red\\ngreen\\n'",
                    preview = 'echo "preview of $1"',
                    confirm = function(item, ctx)
                        Command("sh"):arg({{ "-c", 'echo "$1" > {picked}', "sh", item.text }}):output()
                    end,
                }},
                made = {{
                    finder = function(ctx) return {{ "x1", {{ text = "x2" }}, "skip" }} end,
                    transform = function(line) return line ~= "skip" and {{ text = line .. "!" }} or nil end,
                }},
                broken = {{ finder = "no-such-command" }},
            }},
        }}
        """,
        {
            "C": "plugin picker colors",
            "M": "plugin picker made",
            "B": "plugin picker broken",
            "N": "plugin picker nothing",
        },
    )

    yazi = Yazi(config=config)
    yazi.press("z")
    yazi.wait("Files", "1 / 1")
    yazi.selected("only.txt")  # still read as a file, with its icon
    yazi.press(CTRL_C, "C", "gre")
    yazi.wait("colors", "preview of green")
    yazi.press(ENTER)
    yazi.wait("NOR", gone=["Results"])
    yazi.press("M")
    yazi.wait("1 / 2", "x1!", "x2")
    yazi.press(CTRL_C, "B")
    yazi.wait("not found")
    yazi.press("still here")  # a notification does not take the focus
    yazi.wait("> still here")
    yazi.press(CTRL_C, "N")
    yazi.wait("No source named")
    assert picked.read_text() == "green\n"


def test_cancel():
    yazi = Yazi()
    yazi.press("z", "beta", CTRL_C)
    yazi.wait("NOR", gone=["Results"])
    yazi.press("z")
    yazi.wait("Results", "1 / 4")


setup()
for name, test in list(globals().items()):
    if name.startswith("test_"):
        test()
        print("ok", name)
