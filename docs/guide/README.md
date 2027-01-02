# The living game document

These files are the reference tabs of Cody's living document: https://claude.ai/artifact/SYEbatHwGvEch2LeRRdW1h

They are written by the game itself from its own data, so don't edit them by hand. Its first tab, Plan, is not here: that one is for planning, and belongs to people.

To refresh after changing the game:

1. `godot --headless -- --guide` rewrites every file in this folder (the code is `tests/guide.gd`).
2. `python3 tools/guide/to_docx.py <folder>` turns them into Word files, one per tab (needs `python-docx`).
3. Import each Word file over its tab in the document. Before that, look for edits and comments people left on the tab: those are requests, and they'd be lost.
