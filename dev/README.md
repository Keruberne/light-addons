# Tools and tests

- `*_test.py`: each runs one or more addons in a pretend game (Python 3 with `lupa`, Lua 5.1). `test.py` is the pretend game.
- The other scripts build the data files of the addons from a copy of [Polestar](https://github.com/Polestar-Guides/polestar).

`setup.sh` lays out the working folder, `publish.sh` tests everything and uploads. See `CLAUDE.md`.
