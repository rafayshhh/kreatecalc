"""Inspect ELF LOAD alignment in an APK/AAB/JAR without executing native code.
Usage: python scripts/verify_native_alignment.py path/to/artifact.aab
APK packaging still requires zipalign -c -P 16 4 and a 16 KB device test.
"""
import argparse
import struct
import zipfile


def load_alignments(data):
    if data[:4] != b"\x7fELF" or data[5] != 1:
        raise ValueError("Expected a little-endian ELF library")
    is_64 = data[4] == 2
    offset = struct.unpack_from("<Q" if is_64 else "<I", data, 32 if is_64 else 28)[0]
    size, count = struct.unpack_from("<HH", data, 54 if is_64 else 42)
    result = []
    for index in range(count):
        header = struct.unpack_from("<IIQQQQQQ" if is_64 else "<IIIIIIII", data, offset + index * size)
        if header[0] == 1:
            result.append(header[-1])
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("artifact")
    args = parser.parse_args()
    failures = []
    count = 0
    with zipfile.ZipFile(args.artifact) as archive:
        for item in archive.infolist():
            if not item.filename.endswith(".so"):
                continue
            count += 1
            alignments = load_alignments(archive.read(item))
            passed = bool(alignments) and min(alignments) >= 16384
            print(f"{'PASS' if passed else 'FAIL'} {item.filename}: LOAD alignments {alignments}")
            if not passed:
                failures.append(item.filename)
    if not count:
        raise SystemExit("No native libraries found; nothing verified")
    print(f"Inspected {count} libraries; {len(failures)} alignment failures")
    raise SystemExit(1 if failures else 0)


if __name__ == "__main__":
    main()
