
#!/bin/bash

set -euo pipefail
shopt -s nullglob

OUTPUT="fastqc_summary.csv"
ZIP_FILES=( *.zip )

if (( ${#ZIP_FILES[@]} == 0 )); then
    echo "ERROR: No FastQC ZIP files found"
    exit 1
fi

mkdir -p extracted

declare -A BEFORE
declare -A AFTER
declare -A SEEN

# CSV escaping
csv_escape() {
    local value="$1"
    value="${value//\"/\"\"}"
    printf '"%s"' "$value"
}

# Process FastQC ZIP files
for i in "${!ZIP_FILES[@]}"; do

    zip_file="${ZIP_FILES[$i]}"
    extract_dir="extracted/zip_${i}"

    mkdir -p "$extract_dir"

    echo "Processing: $zip_file"

    unzip -oq "$zip_file" -d "$extract_dir"

    data_file=$(find "$extract_dir" -name "fastqc_data.txt" -type f | head -n 1 || true)

    if [[ -z "$data_file" ]]; then
        echo "WARNING: fastqc_data.txt not found: $zip_file"
        continue
    fi

    filename=""
    total_sequences=""
    sequence_length=""
    gc_content=""

    # Read FastQC data
    while IFS=$'\t' read -r col1 col2 col3; do

        case "$col1" in
            "Filename")
                filename="$col2"
                ;;
            "Total Sequences")
                total_sequences="$col2"
                ;;
            "Sequence length")
                sequence_length="$col2"
                ;;
            "%GC")
                gc_content="$col2"
                ;;
        esac

    done < "$data_file"

    if [[ -z "$filename" ]]; then
        filename=$(basename "$zip_file" "_fastqc.zip")
    fi

    # Remove FastQC suffix
    read_name="${filename%_fastqc}"

    # Remove FASTQ extensions
    read_name=$(printf '%s' "$read_name" | sed -E \
        's/\.fastq(\.gz)?$//I')

    # Detect R1 / R2
    read_type=""

    if [[ "$read_name" =~ ([_.])R?1(_(trimmed|clean|filtered|cutadapt|q20))?$ ]]; then
        read_type="R1"
    elif [[ "$read_name" =~ ([_.])R?2(_(trimmed|clean|filtered|cutadapt|q20))?$ ]]; then
        read_type="R2"
    else
        echo "WARNING: Cannot detect R1/R2: $filename"
        continue
    fi

    # Determine BeforeQC / AfterQC
    stage="Before"

    if [[ "$read_name" =~ (trimmed|clean|filtered|cutadapt|q20) ]]; then
        stage="After"
    fi

    # Remove QC suffix
    sample=$(printf '%s' "$read_name" | sed -E \
        's/([_.])(trimmed|clean|filtered|cutadapt|q20)$//I')

    # Remove read suffix
    sample=$(printf '%s' "$sample" | sed -E \
        's/([_.])R?[12]$//I')

    # Create key using Sample + ReadPair
    key="${sample}|${read_type}"

    echo "Sample: $sample | Read: $read_type | Stage: $stage"

    # Store metrics
    if [[ "$stage" == "Before" ]]; then

        BEFORE["$key"]="${total_sequences}|${sequence_length}|${gc_content}"

    else

        AFTER["$key"]="${total_sequences}|${sequence_length}|${gc_content}"

    fi

done

# Write CSV header
echo "sameple_name,ReadPair,Total_Sequences_BeforeQC,Total_Sequences_AfterQC,Sequence_length_BeforeQC,Sequence_length_AfterQC,%GC_BeforeQC,%GC_AfterQC" > "$OUTPUT"

# Combine BeforeQC and AfterQC
for key in "${!BEFORE[@]}" "${!AFTER[@]}"; do

    [[ -n "$key" ]] || continue

    if [[ -n "${SEEN[$key]:-}" ]]; then
        continue
    fi

    SEEN["$key"]=1

    IFS='|' read -r sample read_type <<< "$key"

    before="${BEFORE[$key]:-||}"
    after="${AFTER[$key]:-||}"

    IFS='|' read -r b_total b_length b_gc <<< "$before"
    IFS='|' read -r a_total a_length a_gc <<< "$after"

    {
        csv_escape "$sample"
        printf ','
        csv_escape "$read_type"
        printf ',%s,%s,%s,%s,%s,%s\n' \
            "$b_total" \
            "$a_total" \
            "$b_length" \
            "$a_length" \
            "$b_gc" \
            "$a_gc"
    } >> "$OUTPUT"

done

echo "Completed: $OUTPUT"

