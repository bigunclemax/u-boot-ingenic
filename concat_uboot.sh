#!/bin/sh

show_help() {
    cat << EOF
Merge vendor SPL with OpenIPC U-Boot

Usage:
    $0 <vendor_spl> <uboot.bin> <output_image>

Parameters:
    vendor_spl    - vendor SPL (first 26KB)
    uboot.bin     - OpenIPC U-Boot image
    output_image  - output file name

Description:
    Merges first 26KB from vendor SPL with OpenIPC U-Boot.
    U-Boot must not exceed 229376 bytes (256KB - 26KB).
EOF
}

if [ $# -ne 3 ]; then
    echo "Error: wrong number of parameters"
    show_help
    exit 1
fi

if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    show_help
    exit 0
fi

SPL_SIZE=26624    # 0x6800
TOTAL_SIZE=262144 # 0x40000 - 0x6800
MAX_UBOOT_SIZE=$((TOTAL_SIZE - SPL_SIZE))

ORIG_UBOOT=$1
OPENIPC_UBOOT=$2
OUT_UBOOT=$3

if [ ! -f "$ORIG_UBOOT" ]; then
    echo "Error: vendor_spl file '$ORIG_UBOOT' not found"
    exit 1
fi

if [ ! -f "$OPENIPC_UBOOT" ]; then
    echo "Error: uboot.bin file '$OPENIPC_UBOOT' not found"
    exit 1
fi

uboot_size=$(stat -c%s "$OPENIPC_UBOOT" 2>/dev/null || stat -f%z "$OPENIPC_UBOOT" 2>/dev/null)
if [ "$uboot_size" -gt "$MAX_UBOOT_SIZE" ]; then
    echo "Error: uboot.bin too large ($uboot_size > $MAX_UBOOT_SIZE bytes)"
    exit 1
fi

dd if=${ORIG_UBOOT} of=${OUT_UBOOT} bs=26624 count=1
dd if=${OPENIPC_UBOOT} of=${OUT_UBOOT} oseek=26624 bs=1

