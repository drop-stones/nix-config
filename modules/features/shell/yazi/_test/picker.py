"""Press the picker's keys in a yazi on a pseudo-terminal and read its screen."""

import fcntl
import os
import pty
import re
import select
import struct
import subprocess
import tempfile
import termios
import time
from pathlib import Path

import pyte

COLUMNS, LINES = 130, 30
DOWN, UP, ENTER, CTRL_C = "\x1b[B", "\x1b[A", "\r", "\x03"

home = Path(tempfile.mkdtemp()).resolve()
work = home / "work"
opened = home / "opened"


def setup():
    for name, text in {
        "alpha/beta.txt": "one\ntwo\nneedle here\n",
        "beta/other.txt": "needle there\n",
        "it's odd/a b.txt": "odd\n",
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
        GHQ_ROOT=str(home / "ghq"),
        EDITOR=str(editor),
        SHELL="/bin/sh",
        TERM="xterm-256color",
    )
    subprocess.run(["git", "init", "-q", home / "ghq/host/me/repo"], check=True)
    # The most used first: the exact name `ghq` is the least used
    for count, name in (4, "ghq/host/me"), (2, "ghq/host"), (1, "ghq"):
        for _ in range(count):
            subprocess.run(["zoxide", "add", home / name], check=True)


class Yazi:
    def __init__(self):
        self.screen = pyte.Screen(COLUMNS, LINES)
        self.stream = pyte.ByteStream(self.screen)
        self.raw = b""
        pid, self.fd = pty.fork()
        if pid == 0:
            time.sleep(0.2)  # until the window size is set
            os.chdir(work)
            os.execvp("yazi", ["yazi"])
        fcntl.ioctl(self.fd, termios.TIOCSWINSZ, struct.pack("HHHH", LINES, COLUMNS, 0, 0))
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
    yazi.wait("Files", "> beta", "1 / 2", "> alpha/beta.txt", "needle here")
    yazi.press(DOWN)
    yazi.wait("2 / 2", "> beta/other.txt", "needle there")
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
    yazi.wait("Directories", "> ~/ghq/host/me ", "~/ghq/host/me/repo")
    yazi.press("ghq")
    yazi.wait("> ~/ghq ")


def test_keys_in_one_go():
    yazi = Yazi()
    yazi.press("Zrepo" + ENTER)
    yazi.wait("~/ghq/host/me/repo", gone=["Results"])


def test_text():
    yazi = Yazi()
    yazi.press("S", "needle here")
    yazi.wait("Text", "> alpha/beta.txt:3:needle here", "1 / 1")
    yazi.press(ENTER)
    end = time.time() + 20
    while not opened.exists() and time.time() < end:
        yazi.read(0.1)
    assert opened.read_text() == "+3 alpha/beta.txt\n"


def test_cancel():
    yazi = Yazi()
    yazi.press("z", "beta", CTRL_C)
    yazi.wait("NOR", gone=["Results"])
    yazi.press("z")
    yazi.wait("Results", "1 / 3")


setup()
for name, test in list(globals().items()):
    if name.startswith("test_"):
        test()
        print("ok", name)
