"""Translation files: binary .loc (the game's format) <-> .tsv (our editable source).

    python -I tools/loc.py totsv <file.loc> <file.tsv>
    python -I tools/loc.py toloc <file.tsv> <file.loc>

TSV: UTF-8, one row per entry: key <TAB> text <TAB> tooltip flag (true/false).
Tabs, newlines and backslashes inside the text are written as \\t, \\n and \\\\.
build.py turns every loc/<name>.tsv into text/db/<name>.loc inside the pack.
"""
import pathlib
import struct
import sys

LOC_MAGIC = b'\xff\xfeLOC\x00'


def read_loc(data: bytes):
    if data[:6] != LOC_MAGIC:
        raise ValueError('not a loc file')
    version, count = struct.unpack_from('<II', data, 6)
    pos, rows = 14, []
    for _ in range(count):
        n = struct.unpack_from('<H', data, pos)[0]; pos += 2
        key = data[pos:pos + 2 * n].decode('utf-16-le'); pos += 2 * n
        n = struct.unpack_from('<H', data, pos)[0]; pos += 2
        text = data[pos:pos + 2 * n].decode('utf-16-le'); pos += 2 * n
        tooltip = bool(data[pos]); pos += 1
        rows.append((key, text, tooltip))
    if pos != len(data):
        raise ValueError(f'trailing bytes in loc file: {len(data) - pos}')
    return version, rows


def write_loc(rows, version: int = 1) -> bytes:
    out = bytearray(LOC_MAGIC + struct.pack('<II', version, len(rows)))
    for key, text, tooltip in rows:
        for s in (key, text):
            b = s.encode('utf-16-le')
            out += struct.pack('<H', len(b) // 2) + b
        out.append(1 if tooltip else 0)
    return bytes(out)


def _escape(s: str) -> str:
    return s.replace('\\', '\\\\').replace('\t', '\\t').replace('\r', '\\r').replace('\n', '\\n')


def _unescape(s: str) -> str:
    out, i = [], 0
    while i < len(s):
        c = s[i]
        if c == '\\' and i + 1 < len(s):
            nxt = s[i + 1]
            out.append({'t': '\t', 'n': '\n', 'r': '\r', '\\': '\\'}.get(nxt, '\\' + nxt))
            i += 2
        else:
            out.append(c)
            i += 1
    return ''.join(out)


def rows_to_tsv(rows) -> str:
    return ''.join(f'{_escape(k)}\t{_escape(t)}\t{"true" if tip else "false"}\n' for k, t, tip in rows)


def tsv_to_rows(text: str):
    rows, seen = [], set()
    for n, line in enumerate(text.splitlines(), 1):
        if not line.strip() or line.startswith('#'):
            continue
        parts = line.split('\t')
        if len(parts) != 3 or parts[2] not in ('true', 'false'):
            raise ValueError(f'line {n}: expected key<TAB>text<TAB>true|false')
        key = _unescape(parts[0])
        if key in seen:
            raise ValueError(f'line {n}: duplicate key {key}')
        seen.add(key)
        rows.append((key, _unescape(parts[1]), parts[2] == 'true'))
    return rows


def main() -> int:
    if len(sys.argv) != 4 or sys.argv[1] not in ('totsv', 'toloc'):
        print(__doc__)
        return 2
    src, dst = pathlib.Path(sys.argv[2]), pathlib.Path(sys.argv[3])
    if sys.argv[1] == 'totsv':
        _, rows = read_loc(src.read_bytes())
        dst.write_text(rows_to_tsv(rows), encoding='utf-8', newline='')
    else:
        dst.write_bytes(write_loc(tsv_to_rows(src.read_text(encoding='utf-8'))))
    print(f'wrote {dst}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
