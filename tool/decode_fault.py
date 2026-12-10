#!/usr/bin/env python3
"""Resolve R5F fault records from a minicom log using the flashed build's ELF."""

import argparse
from pathlib import Path
import re
import subprocess
import sys


FAULT_RECORD = re.compile(
    r"R5F FAULT kind=(0x[0-9a-f]{8}) pc=(0x[0-9a-f]{8}) "
    r"lr=(0x[0-9a-f]{8}) spsr=(0x[0-9a-f]{8}) "
    r"status=0x[0-9a-f]{8} aux=0x[0-9a-f]{8} addr=0x[0-9a-f]{8}",
    re.IGNORECASE,
)
INSTRUCTION = re.compile(r"^\s*([0-9a-f]+):\t([0-9a-f ]+)\t(.+)$", re.MULTILINE)
UNKNOWN_PC = 0xFFFFFFFF


def disassembly(elf):
    listing = subprocess.check_output(["arm-none-eabi-objdump", "-d", str(elf)], text=True)
    return {
        int(address, 16): (len(opcode.replace(" ", "")) // 2, f"{opcode}\t{mnemonic}")
        for address, opcode, mnemonic in INSTRUCTION.findall(listing)
        if not mnemonic.lstrip().startswith(".")
    }


def decode(record, instructions, elf):
    kind, pc, lr, spsr = (int(value, 16) for value in record.groups())
    print(record.group(), flush=True)
    if pc == UNKNOWN_PC and kind == 1 and spsr & 0x20:
        # The undefined-instruction LR points immediately past the Thumb instruction.
        after = lr & ~1
        candidates = [
            after - width
            for width in (2, 4)
            if instructions.get(after - width, (0, ""))[0] == width
        ]
        if len(candidates) == 1:
            pc = candidates[0]
    if pc == UNKNOWN_PC:
        print("No unique faulting instruction address was available.", flush=True)
        return

    pc &= ~1
    instruction = instructions.get(pc)
    if instruction:
        print(f"Instruction at 0x{pc:08x}: {instruction[1]}", flush=True)
    else:
        print(f"No instruction at 0x{pc:08x} in this ELF.", flush=True)
    subprocess.run(
        ["arm-none-eabi-addr2line", "-a", "-f", "-C", "-i", "-e", str(elf), hex(pc)],
        check=True,
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("log", type=argparse.FileType("r"), help="minicom log file or - for stdin")
    parser.add_argument(
        "--elf", type=Path,
        default=Path(__file__).resolve().parents[1] / ".build/hello_world/hello_world.out",
        help="unstripped ELF corresponding to the flashed image",
    )
    args = parser.parse_args()
    instructions = None
    try:
        for line in args.log:
            record = FAULT_RECORD.search(line)
            if record:
                if instructions is None:
                    instructions = disassembly(args.elf)
                decode(record, instructions, args.elf)
    except (OSError, subprocess.CalledProcessError) as error:
        print(error, file=sys.stderr)
        return 1
    if instructions is None:
        print("No complete R5F fault records found.", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
