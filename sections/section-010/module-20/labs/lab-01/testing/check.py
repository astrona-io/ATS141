#!/usr/bin/env python3
"""Grade a Docker lab inside its lab VM.

Run with no argument to grade the whole lab, or with an outcome id to grade
one outcome. Each `if wants('<id>'):` block in live.py belongs to one
outcome. config.yaml lists one validation script per outcome
(validation/validate-<id>.sh), each with its points. The grader prints one
`PASS:` or `FAIL:` line.

Every run first checks that it runs inside this lab's own VM: vm/install.sh
writes the lab name to /etc/astrona-lab-name, and requirements.json names
the lab. Docker commands run with sudo, because astrona runs the graders as
the VM administrator user, not as the learner.

live.py runs with these helpers already defined: wants(), run(), docker(),
inspect(), exists(), running(), http_get(), read_file(), PREFIX and STUDENT.
"""
import json
import os
from pathlib import Path
import subprocess
import sys
import urllib.error
import urllib.request

DIRECTORY = Path(__file__).resolve().parent
REQUIREMENTS = json.loads((DIRECTORY / 'requirements.json').read_text())
LAB = REQUIREMENTS['lab']
PREFIX = REQUIREMENTS['prefix']
MARKER = Path('/etc/astrona-lab-name')
STUDENT = Path('/home/student')
SUDO = [] if os.geteuid() == 0 else ['sudo', '-n']
SELECTED = sys.argv[1] if len(sys.argv) > 1 else None
MATCHED = set()


def wants(outcome):
    """True when this outcome is being graded (or the whole lab is)."""
    if SELECTED is None or SELECTED == outcome:
        MATCHED.add(outcome)
        return True
    return False


def run(args, *, success=True, timeout=30, root=True):
    """Run a command (as root by default) and return the finished process."""
    try:
        result = subprocess.run([*SUDO, *args] if root else args, capture_output=True, text=True, timeout=timeout)
    except FileNotFoundError:
        raise AssertionError('Command not found: ' + args[0])
    if success:
        assert result.returncode == 0, 'Command failed: ' + ' '.join(args[:3])
    return result


def docker(*args, success=True, timeout=30):
    """Run a docker command as root; fail cleanly when Docker is missing."""
    found = run(['sh', '-c', 'command -v docker'], success=False)
    assert found.returncode == 0, 'Docker is not installed on this machine'
    return run(['docker', *args], success=success, timeout=timeout)


def inspect(kind, name):
    """Return the JSON of one container, image, volume or network, or fail."""
    result = docker(kind, 'inspect', name, success=False)
    assert result.returncode == 0, f'Missing {kind} {name}'
    return json.loads(result.stdout)[0]


def exists(kind, name):
    return docker(kind, 'inspect', name, success=False).returncode == 0


def running(name):
    """Return the container JSON when the container runs, or fail."""
    container = inspect('container', name)
    assert container['State']['Running'], f'Container {name} is not running'
    return container


def http_get(url, *, tries=5):
    """Return the body of a GET request, retrying while the server starts."""
    error = None
    for _ in range(tries):
        try:
            with urllib.request.urlopen(url, timeout=5) as response:
                return response.read().decode(errors='replace')
        except (urllib.error.URLError, OSError) as failure:
            error = failure
            run(['sleep', '1'], root=False)
    raise AssertionError(f'No answer from {url}: {error}')


def read_file(path):
    """Return the stripped text of a file, read as root, or fail."""
    result = run(['cat', str(path)], success=False)
    assert result.returncode == 0, f'Missing file {path}'
    return result.stdout.strip()


def main():
    name = run(['cat', str(MARKER)], success=False).stdout.strip()
    if name != LAB:
        print('FAIL: Refusing to grade outside the VM of ' + LAB)
        sys.exit(1)
    live = DIRECTORY / 'live.py'
    exec(compile(live.read_text(), str(live), 'exec'), globals())
    assert SELECTED is None or SELECTED in MATCHED, 'Unknown outcome: ' + SELECTED
    print('PASS: ' + (SELECTED or 'every outcome'))


if __name__ == '__main__':
    try:
        main()
    except (AssertionError, KeyError, ValueError, IndexError, json.JSONDecodeError, subprocess.SubprocessError) as error:
        print('FAIL: ' + str(error))
        sys.exit(1)
