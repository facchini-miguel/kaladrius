"""The restore tests leave nothing behind (0.72.10): the throwaway PostgreSQL that test_restore.sh
(the server's weekly test) and test_backup.sh (a backup's test from a computer) start is removed
with its anonymous volume, the restored copy of the backup. `docker rm -f` alone left one volume of
production's data on the server every week, since removing a `--rm` container by hand skips the
removal of its volumes."""

import re
from pathlib import Path

import pytest

ROOT_DIR = Path(__file__).resolve().parent.parent
SCRIPTS = ["deploy/server/test_restore.sh", "deploy/test_backup.sh"]


@pytest.mark.parametrize("script", SCRIPTS)
def test_the_throwaway_database_goes_with_its_volume(script):
    text = (ROOT_DIR / script).read_text()
    throwaway = re.search(r"docker run -d --rm --name \"\$CONTAINER\"", text)
    assert throwaway, f"{script}: no throwaway container"
    removals = re.findall(r"docker rm (-[a-z]+)", text)
    assert removals, f"{script}: the container is never removed"
    for flags in removals:
        kept = f"{script}: `docker rm {flags}` keeps the container's volume (the restored data)"
        assert "v" in flags, kept
