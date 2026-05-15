#!/bin/bash
# =============================================================================
# KI5IZA Logbook Update Script
# Adds a new QSO entry to logbook.html
# Usage: ./add_qso.sh  (interactive)
#    or: ./add_qso.sh -d DATE -t TIME -c CALL -b BAND -m MODE -s RST_SENT -r RST_RCVD -x DXCC -q QSL
# =============================================================================

LOGBOOK="${1:-/var/www/ki5iza/html/logbook.html}"

# If not on the server yet, default to local copy
if [ ! -f "$LOGBOOK" ]; then
    LOGBOOK="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/logbook.html"
fi

if [ ! -f "$LOGBOOK" ]; then
    echo "[ERROR] logbook.html not found at: $LOGBOOK"
    echo "Usage: $0 [path/to/logbook.html]"
    exit 1
fi

# ---- Parse flags if provided ----
DATE_VAL="" TIME_VAL="" CALL_VAL="" BAND_VAL="" MODE_VAL=""
RST_S="" RST_R="" DXCC_VAL="" QSL_VAL=""

while getopts "d:t:c:b:m:s:r:x:q:" opt; do
    case $opt in
        d) DATE_VAL="$OPTARG" ;;
        t) TIME_VAL="$OPTARG" ;;
        c) CALL_VAL="$OPTARG" ;;
        b) BAND_VAL="$OPTARG" ;;
        m) MODE_VAL="$OPTARG" ;;
        s) RST_S="$OPTARG" ;;
        r) RST_R="$OPTARG" ;;
        x) DXCC_VAL="$OPTARG" ;;
        q) QSL_VAL="$OPTARG" ;;
    esac
done

echo "============================================"
echo "  KI5IZA Logbook - Add QSO Entry"
echo "  Logbook: $LOGBOOK"
echo "============================================"
echo ""

# ---- Interactive prompts for any missing values ----
if [ -z "$DATE_VAL" ]; then
    read -p "Date (UTC) [e.g. $(date -u +%Y-%m-%d)]: " DATE_VAL
    DATE_VAL="${DATE_VAL:-$(date -u +%Y-%m-%d)}"
fi

if [ -z "$TIME_VAL" ]; then
    read -p "Time (UTC) [e.g. $(date -u +%H%M)]: " TIME_VAL
    TIME_VAL="${TIME_VAL:-$(date -u +%H%M)}"
fi

if [ -z "$CALL_VAL" ]; then
    read -p "Callsign worked: " CALL_VAL
fi

if [ -z "$BAND_VAL" ]; then
    echo "Band options: 160m 80m 40m 20m 17m 15m 12m 10m 6m 2m 70cm"
    read -p "Band: " BAND_VAL
fi

if [ -z "$MODE_VAL" ]; then
    echo "Mode options: SSB CW FT8 FT4 RTTY FM AM DMR JS8"
    read -p "Mode: " MODE_VAL
fi

if [ -z "$RST_S" ]; then
    read -p "RST Sent [59 / 599 / -10 etc]: " RST_S
fi

if [ -z "$RST_R" ]; then
    read -p "RST Received: " RST_R
fi

if [ -z "$DXCC_VAL" ]; then
    read -p "DXCC / Country [e.g. USA, Japan, Germany]: " DXCC_VAL
fi

if [ -z "$QSL_VAL" ]; then
    echo "QSL options: LoTW eQSL Direct Bureau None"
    read -p "QSL method: " QSL_VAL
    QSL_VAL="${QSL_VAL:-None}"
fi

# Uppercase the callsign
CALL_VAL="${CALL_VAL^^}"

echo ""
echo "--- New QSO Entry ---"
echo "  Date    : $DATE_VAL"
echo "  Time    : ${TIME_VAL}Z"
echo "  Call    : $CALL_VAL"
echo "  Band    : $BAND_VAL"
echo "  Mode    : $MODE_VAL"
echo "  RST S/R : $RST_S / $RST_R"
echo "  DXCC    : $DXCC_VAL"
echo "  QSL     : $QSL_VAL"
echo ""
read -p "Add this entry? [Y/n]: " CONFIRM
CONFIRM="${CONFIRM:-Y}"
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 0
fi

# ---- Build the new HTML table row ----
NEW_ROW="                        <tr>\n                            <td>${DATE_VAL}</td><td>${TIME_VAL}Z</td><td>${CALL_VAL}</td>\n                            <td>${BAND_VAL}</td><td>${MODE_VAL}</td><td>${RST_S}</td><td>${RST_R}</td>\n                            <td>${DXCC_VAL}</td><td>${QSL_VAL}</td>\n                        </tr>"

# Insert the new row after the table header row (after the </tr> that closes the <th> row)
# We target the unique marker line just after the header row in the QSOs table
MARKER='<th>QSL<\/th>'

if ! grep -q "th>QSL<" "$LOGBOOK"; then
    echo "[ERROR] Could not find QSO table header in $LOGBOOK. Has the file been modified?"
    exit 1
fi

# Use sed to insert after the closing </tr> that follows the QSL header
sed -i "/${MARKER}/{
    n
    a\\${NEW_ROW}
}" "$LOGBOOK"

echo ""
echo "[OK] QSO added to $LOGBOOK"
echo ""

# ---- Optionally update the Total QSOs count in the sidebar ----
CURRENT=$(grep -oP 'Total QSOs: \K[0-9]+' "$LOGBOOK" | head -1)
if [ -n "$CURRENT" ]; then
    NEW_COUNT=$((CURRENT + 1))
    sed -i "s/Total QSOs: ${CURRENT}/Total QSOs: ${NEW_COUNT}/" "$LOGBOOK"
    echo "[OK] Total QSOs updated: $CURRENT -> $NEW_COUNT"
fi

echo ""
echo "Done. View your logbook to confirm the entry."
echo "If deployed, run: sudo cp logbook.html /var/www/ki5iza/html/logbook.html"
echo ""
