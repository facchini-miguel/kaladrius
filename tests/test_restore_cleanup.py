"""The restore tests leave nothing behind (0.72.10): the throwaway PostgreSQL that test_restore.sh
(the server's weekly test), test_backup.sh (a backup's test from a computer) and the manual test of
the backup and restore page start is removed with its anonymous volume, the restored copy of the
backup. `docker rm -f` alone left one volume of
production's data on the server every week, since removing a `--rm` container by hand skips the
removal of its volumes."""

import re
from pathlib import Path

import pytest

ROOT_DIR = Path(__file__).resolve().parent.parent
SCRIPTS = ["deploy/server/test_restore.sh", "deploy/test_backup.sh"]
DOCS = [
    "docs/docs/operations/backup-restore.md",
    "docs/i18n/es/docusaurus-plugin-content-docs/current/operations/backup-restore.md",
    "docs/i18n/pt-BR/docusaurus-plugin-content-docs/current/operations/backup-restore.md",
]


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


@pytest.mark.parametrize("page", DOCS)
def test_the_manual_test_removes_its_volume_too(page):
    text = (ROOT_DIR / page).read_text()
    assert "docker run -d --rm --name teste-backup" in text, f"{page}: no manual backup test"
    removals = re.findall(r"docker rm (-[a-z]+) teste-backup", text)
    assert removals, f"{page}: the manual test never removes its container"
    for flags in removals:
        assert "v" in flags, f"{page}: `docker rm {flags} teste-backup` keeps the restored data"
