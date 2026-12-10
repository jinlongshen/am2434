"""Extract flash-backed .data and exclude its segment from the SBL load image."""

import argparse
from pathlib import Path
import struct

from elftools.elf.elffile import ELFFile


def split_data(source, boot_elf, flash_data, load_address):
    with source.open("rb") as stream:
        elf = ELFFile(stream)
        if elf.elfclass != 32 or not elf.little_endian or elf["e_machine"] != "EM_ARM":
            raise ValueError("Expected a little-endian 32-bit ARM firmware ELF.")

        data = elf.get_section_by_name(".data")
        if data is None or data["sh_size"] == 0:
            raise ValueError("The firmware has no initialized .data section.")

        matches = [
            (index, segment)
            for index, segment in enumerate(elf.iter_segments())
            if segment["p_type"] == "PT_LOAD" and segment.section_in_segment(data)
        ]
        if len(matches) != 1:
            raise ValueError("Expected one dedicated load segment for .data.")

        index, segment = matches[0]
        if (
            segment["p_paddr"] != load_address
            or segment["p_vaddr"] != data["sh_addr"]
            or segment["p_offset"] != data["sh_offset"]
            or segment["p_filesz"] != data["sh_size"]
            or segment["p_memsz"] != data["sh_size"]
        ):
            raise ValueError(".data does not match the reserved flash load segment.")

        payload = data.data()
        phdr_offset = elf["e_phoff"] + index * elf["e_phentsize"]
        stream.seek(0)
        image = bytearray(stream.read())

    # PT_NULL excludes this program header from TI's MCELF packer. Keep the
    # original ELF unchanged so it retains the RAM addresses and debug symbols.
    struct.pack_into("<I", image, phdr_offset, 0)
    boot_elf.write_bytes(image)
    flash_data.write_bytes(payload)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("boot_elf", type=Path)
    parser.add_argument("flash_data", type=Path)
    parser.add_argument("load_address", type=lambda value: int(value, 0))
    args = parser.parse_args()
    try:
        split_data(args.source, args.boot_elf, args.flash_data, args.load_address)
    except ValueError as error:
        parser.exit(1, f"{error}\n")
