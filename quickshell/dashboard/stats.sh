#!/usr/bin/env bash
# stats.sh - feed for the quickshell dashboard.
#   stats.sh fast   -> cpu, memory, swap, load, uptime, gpu, thermal  (1 Hz)
#   stats.sh disk   -> mount usage + top growth from disk-snap         (30 s)
# Emits a single JSON object on stdout.

set -euo pipefail

MODE="${1:-fast}"
CPU_STATE="${XDG_RUNTIME_DIR:-/tmp}/qs-dashboard-cpu"

cpu_pct() {
  local cpu user nice sys idle iowait irq softirq steal rest
  read -r cpu user nice sys idle iowait irq softirq steal rest < /proc/stat

  local total=$(( user + nice + sys + idle + iowait + irq + softirq + steal ))
  local idle_total=$(( idle + iowait ))

  local prev_total=0 prev_idle=0
  [ -r "$CPU_STATE" ] && read -r prev_total prev_idle < "$CPU_STATE"
  printf '%s %s\n' "$total" "$idle_total" > "$CPU_STATE"

  local dt=$(( total - prev_total ))
  local di=$(( idle_total - prev_idle ))
  if [ "$dt" -le 0 ]; then
    printf '0.0'
    return
  fi
  awk -v a="$dt" -v b="$di" 'BEGIN{ printf "%.1f", (a - b) * 100 / a }'
}

fast() {
  local cpu mem_total mem_avail swap_total swap_free
  cpu=$(cpu_pct)

  local mt ma st sf
  read -r mt ma st sf < <(
    awk '
      /^MemTotal:/     { t = $2 }
      /^MemAvailable:/ { a = $2 }
      /^SwapTotal:/    { u = $2 }
      /^SwapFree:/     { f = $2 }
      END { printf "%d %d %d %d\n", t * 1024, a * 1024, u * 1024, f * 1024 }
    ' /proc/meminfo
  )
  mem_total=$mt mem_avail=$ma swap_total=$st swap_free=$sf

  local load1 load5 load15 rest
  read -r load1 load5 load15 rest < /proc/loadavg

  # battery: first BAT* device; remain is minutes left, only while discharging
  local bat='null'
  local p
  for p in /sys/class/power_supply/BAT*; do
    [ -r "$p/capacity" ] || continue
    local pct state ac=false remain=0 cn cf cur in_charge=false
    pct=$(cat "$p/capacity" 2>/dev/null || echo 0)
    state=$(cat "$p/status" 2>/dev/null || echo unknown)
    [ "$state" = "Charging" ] && in_charge=true
    for a in /sys/class/power_supply/A*/online /sys/class/power_supply/AC*/online; do
      [ -r "$a" ] && [ "$(cat "$a" 2>/dev/null)" = "1" ] && ac=true
    done
    cn=$(cat "$p/charge_now" 2>/dev/null || echo 0)
    cf=$(cat "$p/charge_full" 2>/dev/null || echo 0)
    cur=$(cat "$p/current_now" 2>/dev/null || echo 0)
    if [ "$state" = "Discharging" ] && [ "$cur" -gt 0 ] 2>/dev/null; then
      remain=$(awk -v n="$cn" -v i="$cur" 'BEGIN { printf "%d", n / i * 60 }')
    fi
    bat=$(printf '{"pct":%s,"state":"%s","ac":%s,"in_charge":%s,"remain":%s}' \
      "$pct" "$state" "$ac" "$in_charge" "$remain")
    break
  done

  local uptime_s cores
  uptime_s=$(awk -F. '{ print $1 }' /proc/uptime)
  cores=$(nproc 2>/dev/null || echo 0)

  local gpu='null'
  if command -v nvidia-smi >/dev/null 2>&1; then
    gpu=$(nvidia-smi \
      --query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu \
      --format=csv,noheader,nounits 2>/dev/null | head -n1 \
      | awk -F', *' 'NF==4 { printf "{\"util\":%s,\"memUsed\":%s,\"memTotal\":%s,\"temp\":%s}", $1, $2, $3, $4 }')
    [ -z "$gpu" ] && gpu='null'
  fi

  # highest reading across CPU-ish sensor chips; falls back to null rather
  # than a wrong number, since sensors -j is not always valid JSON.
  local thermal='{"temp":null}'
  if command -v sensors >/dev/null 2>&1; then
    thermal=$(sensors -j 2>/dev/null | jq -c '
      [ to_entries[] | select(.value | type == "object")
        | select(.key | test("coretemp|k10temp|zenpower|alienware|dell_ddv|dell_smm"))
        | .value | to_entries[] | select(.value | type == "object")
        | .value | to_entries[] | select(.key | test("^(temp[0-9]*|CPU)_input$"))
        | .value | numbers ]
      | if length > 0 then { temp: (max | round) } else { temp: null } end
    ' 2>/dev/null || echo '{"temp":null}')
  fi

  printf '{"cpu":%s,"mem":{"total":%s,"used":%s},"swap":{"total":%s,"used":%s},"load":[%s,%s,%s],"uptime":%s,"cores":%s,"gpu":%s,"thermal":%s,"battery":%s}\n' \
    "$cpu" \
    "$mem_total" "$(( mem_total - mem_avail ))" \
    "$swap_total" "$(( swap_total - swap_free ))" \
    "$load1" "$load5" "$load15" \
    "$uptime_s" "${cores:-0}" "$gpu" "$thermal" "$bat"
}

disk() {
  local disks growth snaps last
  local -a list=()

  disks=$(df -B1 -x tmpfs -x devtmpfs -x efivarfs -x squashfs -x overlay 2>/dev/null \
    | awk 'NR > 1 && $6 !~ /^\/tmp\/\.mount/ {
        printf "{\"mnt\":\"%s\",\"used\":%s,\"size\":%s},", $6, $3, $2
      }' | sed 's/,$//')

  growth=$("$HOME/.local/bin/disk-snap" diff 2>/dev/null | tail -n +3 | head -n 6 \
    | awk -F'\t' 'NF == 2 {
        gsub(/"/, "", $2)
        printf "{\"d\":\"%s\",\"path\":\"%s\"},", $1, $2
      }' | sed 's/,$//')

  mapfile -t list < <("$HOME/.local/bin/disk-snap" list 2>/dev/null | sed '/^$/d')
  snaps=${#list[@]}
  last="${list[0]:-}"

  printf '{"disks":[%s],"growth":[%s],"snapshots":%s,"last":"%s"}\n' \
    "$disks" "$growth" "$snaps" "$last"
}

case "$MODE" in
  fast) fast ;;
  disk) disk ;;
  *)    printf 'usage: stats.sh [fast|disk]\n' >&2; exit 1 ;;
esac
