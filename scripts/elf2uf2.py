#!/usr/bin/env python3
"""
elf2uf2.py - Standalone ELF/BIN to UF2 Converter for RP2040 (Raspberry Pi Pico)
Converts ELF or raw binary to Microsoft UF2 format compatible with RP2040 ROM Bootloader.
"""

import sys
import struct
import subprocess
import os

UF2_MAGIC_START0 = 0x0A324655
UF2_MAGIC_START1 = 0x9E5D5157
UF2_MAGIC_END    = 0x0AB16F30
UF2_FLAG_FAMILY_ID_PRESENT = 0x00002000
RP2040_FAMILY_ID = 0xe48bff56  # Official Raspberry Pi RP2040 Family ID
FLASH_BASE_ADDR  = 0x10000000  # Default RP2040 XIP Flash base address

def convert_bin_to_uf2(bin_data: bytes, output_uf2_path: str, base_addr: int = FLASH_BASE_ADDR, family_id: int = RP2040_FAMILY_ID):
    payload_size = 256
    num_blocks = (len(bin_data) + payload_size - 1) // payload_size
    
    with open(output_uf2_path, "wb") as f_out:
        for block_no in range(num_blocks):
            target_addr = base_addr + block_no * payload_size
            chunk = bin_data[block_no * payload_size : (block_no + 1) * payload_size]
            # Pad chunk to 256 bytes if smaller
            if len(chunk) < payload_size:
                chunk = chunk + b"\x00" * (payload_size - len(chunk))
            
            # 32-byte header
            header = struct.pack(
                "<IIIIIIII",
                UF2_MAGIC_START0,
                UF2_MAGIC_START1,
                UF2_FLAG_FAMILY_ID_PRESENT,
                target_addr,
                payload_size,
                block_no,
                num_blocks,
                family_id
            )
            # 476-byte data area (256 bytes payload + 220 bytes zero padding)
            data_area = chunk + (b"\x00" * 220)
            # 4-byte footer
            footer = struct.pack("<I", UF2_MAGIC_END)
            
            # Write 512-byte block
            f_out.write(header + data_area + footer)

def main():
    if len(sys.argv) < 3:
        print(f"Usage: {sys.argv[0]} <input.elf | input.bin> <output.uf2>")
        sys.exit(1)

    input_file = sys.argv[1]
    output_file = sys.argv[2]

    if not os.path.exists(input_file):
        print(f"[ERROR] Input file not found: {input_file}")
        sys.exit(1)

    # If input is ELF, convert to BIN first using arm-none-eabi-objcopy
    if input_file.lower().endswith(".elf"):
        bin_file = input_file[:-4] + ".bin"
        hex_file = input_file[:-4] + ".hex"
        
        # Run arm-none-eabi-objcopy to produce .bin
        try:
            subprocess.run(["arm-none-eabi-objcopy", "-O", "binary", input_file, bin_file], check=True)
            subprocess.run(["arm-none-eabi-objcopy", "-O", "ihex", input_file, hex_file], check=True)
        except Exception as e:
            print(f"[ERROR] Failed to run objcopy: {e}")
            sys.exit(1)

        with open(bin_file, "rb") as f:
            bin_data = f.read()
    else:
        with open(input_file, "rb") as f:
            bin_data = f.read()

    convert_bin_to_uf2(bin_data, output_file)
    print(f"[SUCCESS] Generated UF2: {output_file} ({len(bin_data)} bytes binary -> {os.path.getsize(output_file)} bytes UF2)")

if __name__ == "__main__":
    main()
