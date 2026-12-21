"""Offline checks for CurseForge release notes synchronization."""
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from curseforge_changelog import (changelog_marker_name, latest_changelog_marker,
                                   normalize_changelog, sync_existing_changelog)


class ChangelogTests(unittest.TestCase):
    def test_strip_hidden_release_markers_but_keep_notes(self):
        notes = '## Update\n<!-- ShaaenFCT:changelog:start -->\n\n- Fix\n<!-- end -->'
        self.assertEqual(normalize_changelog(notes), '## Update\n\n- Fix')

    def test_latest_marker_handles_changelog_reverts(self):
        release = {'assets': [
            {'name': 'CurseForge_Changelog_v0.7.52_old.json', 'created_at': '2026-01-01'},
            {'name': 'CurseForge_Changelog_v0.7.52_new.json', 'created_at': '2026-01-02'},
        ]}
        self.assertEqual(latest_changelog_marker(release, 'v0.7.52')['name'],
                         'CurseForge_Changelog_v0.7.52_new.json')

    def test_does_not_repeat_sync_when_notes_are_unchanged(self):
        notes = 'Full release notes'
        release = {'assets': [{'name': changelog_marker_name('v0.7.52', notes),
                               'created_at': '2026-12-21'}]}
        with tempfile.TemporaryDirectory() as temp:
            called = []
            self.assertFalse(sync_existing_changelog(release, 'v0.7.52', 42,
                                                     'fake-token', notes, temp,
                                                     lambda *args: called.append(args)))
            self.assertEqual(called, [])

    def test_update_only_changelog_and_never_reuploads_zip(self):
        with tempfile.TemporaryDirectory() as temp:
            calls = []
            def fake_gh(*args):
                calls.append(args)
                if args[:2] == ('release', 'download'):
                    (Path(temp) / 'CurseForge_v0.7.52.json').write_text(json.dumps({
                        'tag': 'v0.7.52', 'curseforgeProjectId': 42,
                        'curseforgeFileId': 1337,
                    }), encoding='utf-8')
            class Result:
                returncode = 0
                stdout = '{"id":1337}'
            with patch('curseforge_changelog.subprocess.run', return_value=Result()) as run:
                self.assertTrue(sync_existing_changelog({'assets': []}, 'v0.7.52',
                    42, 'fake-token', '## New fixes', temp, fake_gh))
            args = run.call_args.args[0]
            self.assertIn('https://wow.curseforge.com/api/projects/42/update-file', args)
            self.assertIn('metadata=' + json.dumps({
                'fileID': 1337, 'changelog': '## New fixes',
                'changelogType': 'markdown'}, ensure_ascii=False), args)
            self.assertFalse(any('file=@' in v for v in args))
            self.assertEqual(calls[-1][-1], '--clobber')


if __name__ == '__main__':
    unittest.main()
