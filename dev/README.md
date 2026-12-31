# Tools and tests

- `*_test.py`: each runs one or more addons in a pretend game (Python 3 with `lupa`, Lua 5.1). `test.py` is the pretend game.
- The other scripts build the data files of the addons from a copy of [Polestar](https://github.com/Polestar-Guides/polestar).

The scripts expect the files of this folder and the five addon folders together in `/home/claude/build`, and Polestar in `/home/claude/src/polestar`.
Run all tests from that folder: `for t in *_test.py; do python3 $t >/dev/null 2>&1 && echo ok || echo "FAIL $t"; done`
