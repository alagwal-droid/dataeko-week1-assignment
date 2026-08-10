#!/bin/bash

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <log-file>" >&2
    exit 1
fi

if [ ! -f "$1" ]; then
    echo "Error: file not found: $1" >&2
    exit 2
fi

lines=$(wc -l < "$1" | tr -d ' ')

printf 'LOG SUMMARY\n'
printf '===========\n'
printf 'File:  %s\n' "$1"
printf 'Lines: %s\n' "$lines"

info=$(awk '$3 == "INFO" {count++} END {print count+0}' "$1")
warn=$(awk '$3 == "WARN" {count++} END {print count+0}' "$1")
error=$(awk '$3 == "ERROR" {count++} END {print count+0}' "$1")

printf '\nLevel counts\n'
printf '  INFO    %4d\n' "$info"
printf '  WARN    %4d\n' "$warn"
printf '  ERROR   %4d\n' "$error"

error_services=$(awk '$3 == "ERROR" {count[$4]++} END {for (service in count) print count[service], service}' "$1" | sort -nr)

printf '\nErrors by service\n'
printf '%s\n' "$error_services" | while read -r count service; do
    printf '  %-15s %4d\n' "$service" "$count"
done

worst_count=$(printf '%s\n' "$error_services" | head -n 1 | awk '{print $1}')
worst_service=$(printf '%s\n' "$error_services" | head -n 1 | awk '{print $2}')

printf '\nWorst service: %s (%d errors)\n' "$worst_service" "$worst_count"
