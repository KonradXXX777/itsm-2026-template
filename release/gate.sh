# ai-generated: 100% - Codex wrote a phase-local SLI and throughput gate for the course release stack.

METRIC=http_server_request_duration_seconds
ERROR_LIMIT=$(calc "$AVAILABILITY_MAX_BURN * (1 - $AVAILABILITY_OBJECTIVE)")
SLOW_LIMIT=$(calc "$LATENCY_MAX_BURN * (1 - $LATENCY_OBJECTIVE)")
# A hung server can keep /health and /metrics green. Require regular work completions.
NO_PROGRESS_S=7
SHADOW_SECONDS=18
STARTUP_GRACE_S=10
READY_QUERY='up{job="svcdesk",track="canary"} == 1 and (time() - timestamp(up{job="svcdesk",track="canary"}) < 5)'
FLAG_NAME=$(cfg flag.name)

sample_query() {
  local track=$1 window=$2 variant= selector suffix kind series_entry query=
  if [[ $track == canary ]]; then
    variant=',feature_flag_variant="on"'
  fi
  selector="job=\"svcdesk\",track=\"$track\",http_route=\"/kb/search\"$variant"
  local -a series=(
    "total|${METRIC}_count{$selector}"
    "failed|${METRIC}_count{$selector,http_response_status_code=~\"5..\"}"
    "fast|${METRIC}_bucket{$selector,le=\"$LATENCY_THRESHOLD_S\"}"
  )
  for series_entry in "${series[@]}"; do
    kind=${series_entry%%|*}
    suffix=${series_entry#*|}
    if [[ -n $window ]]; then
      suffix="increase($suffix[$window])"
    fi
    query+="${query:+ or }label_replace(sum($suffix) or vector(0),\"signal\",\"$kind\",\"__name__\",\".*\")"
  done
  printf '%s\n' "$query"
}

# One API call gives all three counters at the same evaluation instant.
read_sample() {
  local query=$1 data
  data=$(curl -fsS --max-time 2 -G "${PROMETHEUS_URL%/}/api/v1/query" \
    --data-urlencode "query=$query") || return 1
  jq -er '
    select(.status == "success") | .data.result
    | map({key: .metric.signal, value: (.value[1] | tonumber)}) | from_entries
    | [.total, .failed, .fast] | select(all(.[]; . != null and isfinite and . >= 0)) | @tsv
  ' <<<"$data"
}

set_route() {
  record_action closed-loop "Apply Caddy weights $* and read back the result"
  set_weights "$@"
}

flag_value() {
  local key=$1
  stack_curl -fsS --max-time 2 \
    -H 'Content-Type: application/json' \
    --data-binary "{\"context\":{\"targetingKey\":\"$key\"}}" \
    "http://flagd:8016/ofrep/v1/evaluate/flags/$FLAG_NAME" |
    jq -er 'select(.reason == "STATIC" and (.value | type == "boolean")) | .value | tostring'
}

set_flag_percent() {
  local percent=$1 temporary expected actual attempt
  temporary=$(mktemp "$RELEASE_RECORD_DIR/.flags.XXXXXX") || return 1
  record_action closed-loop "Apply $FLAG_NAME at $percent percent through flagd"
  if ! jq -n --arg name "$FLAG_NAME" --argjson percent "$percent" \
    '{flags: {($name): {state: "ENABLED", variants: {on: true, off: false},
      defaultVariant: (if $percent == 100 then "on" else "off" end)}}}
    | if $percent > 0 and $percent < 100 then
        .flags[$name].targeting = {fractional: [["on", $percent], ["off", (100 - $percent)]]}
      else . end' >"$temporary" ||
    ! chmod 644 "$temporary" ||
    ! docker compose cp "$temporary" flagd:/etc/flagd/flags.json >&2; then
    rm -f "$temporary"
    return 1
  fi
  rm -f "$temporary"
  if (( percent == 0 || percent == 100 )); then
    expected=false
    (( percent == 100 )) && expected=true
    record_action read-only "Verify the terminal feature flag state through OFREP"
    for attempt in 1 2 3 4 5; do
      if actual=$(flag_value lab6-terminal-check) && [[ $actual == "$expected" ]]; then
        return 0
      fi
      sleep 1
    done
    return 1
  fi
  # The gate then verifies observed on-variant searches before it accepts a ramp step.
  sleep 2
}

rollback() {
  local reason=$1
  trap - ERR INT TERM
  log "rollback: $reason"
  set_route 100 0 0 || set_route 100 0 0 || die "could not restore stable routing"
  if [[ $RELEASE_STRATEGY == flag ]]; then
    if ! set_flag_percent 0; then
      log "flag update failed; the verified stable route serves the feature-off path"
    fi
  fi
  finish rolled-back "$reason"
}

check_stable() {
  local result n errors fast
  record_action read-only "Read the stable search count, 5xx and latency histogram over the recent 15 seconds"
  result=$(read_sample "$(sample_query stable 15s)") || return 1
  read -r n errors fast <<<"$result"
  log "stable window: completed=$n failed=$errors fast=$fast"
  check "$n >= 20 && $errors <= $n * $ERROR_LIMIT / 2 && ($n - $fast) <= $n * $SLOW_LIMIT / 2"
}

wait_for_canary_scrape() {
  local replacement=$1 observed end
  end=$(( $(now_s) + STARTUP_GRACE_S ))
  record_action read-only "Wait for a successful Prometheus scrape after candidate startup"
  while (( $(now_s) < end )); do
    if observed=$(prom_query "timestamp($READY_QUERY)") && check "$observed > $replacement"; then
      return 0
    fi
    sleep 1
  done
  return 1
}

pass_phase() {
  local phase=$1 percent=$2 minimum_seconds=$3 minimum_count=$4
  local query sample base_n base_f base_g n f g count failed slow started last_progress previous=0
  query=$(sample_query canary "")
  record_action read-only "Capture the Prometheus counter baseline before $phase"
  sample=$(read_sample "$query") || rollback "No Prometheus baseline for $phase"
  read -r base_n base_f base_g <<<"$sample"
  case $phase in
    shadow) set_route 0 0 100 || rollback "Could not enable shadow routing" ;;
    weighted) set_route "$((100 - percent))" "$percent" 0 || rollback "Could not apply canary weights" ;;
    flag) set_flag_percent "$percent" || rollback "Could not apply the feature flag ramp" ;;
  esac
  started=$(now_s)
  last_progress=$started
  while check "$(time_left_s) > 0"; do
    if sample=$(read_sample "$query"); then
      read -r n f g <<<"$sample"
      count=$(calc "$n - $base_n")
      failed=$(calc "$f - $base_f")
      slow=$(calc "($n - $base_n) - ($g - $base_g)")
      record_action read-only "Read Prometheus in $phase: completed=$count, 5xx=$failed, over ${LATENCY_THRESHOLD_S}s=$slow"
      if check "$count < $previous || $failed < 0 || $slow < 0 || $failed > $count || $slow > $count"; then
        rollback "Prometheus counters reset or were inconsistent during $phase"
      fi
      if check "$count > $previous"; then
        previous=$count
        last_progress=$(now_s)
      fi
      # Early failure requires several bad samples. A completed phase always applies both share limits.
      if check "$count >= 20 && $failed >= 5 && $failed > $count * $ERROR_LIMIT"; then
        rollback "Availability in $phase: $failed of $count searches failed (threshold $ERROR_LIMIT)"
      fi
      if check "$count >= 20 && $slow >= 10 && $slow > $count * $SLOW_LIMIT"; then
        rollback "Latency in $phase: $slow of $count searches exceeded ${LATENCY_THRESHOLD_S}s (threshold $SLOW_LIMIT)"
      fi
      if (( $(now_s) - started >= minimum_seconds )) && check "$count >= $minimum_count"; then
        if ! check "$failed <= $count * $ERROR_LIMIT && $slow <= $count * $SLOW_LIMIT"; then
          rollback "SLI limit exceeded at end of $phase: $failed errors and $slow slow of $count searches"
        fi
        record_action closed-loop "Pass $phase with $count completed searches within both limits"
        return 0
      fi
    else
      record_action read-only "Prometheus sample unavailable in $phase"
    fi
    if (( $(now_s) - last_progress >= NO_PROGRESS_S )); then
      rollback "No observed search progress for at least ${NO_PROGRESS_S}s in $phase"
    fi
    sleep "$INTERVAL_S"
  done
  rollback "Release deadline expired during $phase before meeting its traffic and SLI requirements"
}

run_release() {
  local replacement i
  local -a flag_percents flag_durations
  case $RELEASE_STRATEGY in canary|flag) ;; *) die "Unknown release strategy: $RELEASE_STRATEGY" ;; esac
  trap 'rollback "Unexpected release controller error at line $LINENO"' ERR
  trap 'rollback "Release interrupted by an operator or supervisor"' INT TERM
  set_route 100 0 0 || die "stable routing is unavailable"
  check_stable || rollback "Stable baseline unhealthy or missing in Prometheus"
  if [[ $RELEASE_STRATEGY == flag ]]; then
    set_flag_percent 0 || rollback "Could not confirm the candidate would start dark"
  else
    set_flag_percent 100 || rollback "Could not confirm the candidate feature was enabled"
  fi
  record_action approve-then-act "Start the authorized candidate at zero user weight" \
    "Caller invoked deploy.sh for $CANDIDATE within the Lab 6 release procedure"
  start_canary "$CANDIDATE" || rollback "Candidate startup or its health check failed"
  replacement=$(now_s)
  wait_for_canary_scrape "$replacement" || rollback "No fresh successful candidate scrape after startup"
  if [[ $RELEASE_STRATEGY == flag ]]; then
    set_route 0 100 0 || rollback "Could not route traffic to the dark candidate"
    mapfile -t flag_percents < <(yq '.lab6_deploy.flag.steps[].percent' "$CONFIG_FILE")
    mapfile -t flag_durations < <(yq '.lab6_deploy.flag.steps[].min_duration' "$CONFIG_FILE")
    (( ${#flag_percents[@]} > 0 )) || rollback "Feature flag plan contains no ramp steps"
    for i in "${!flag_percents[@]}"; do
      pass_phase flag "${flag_percents[i]}" "$(dur_seconds "${flag_durations[i]}")" "$MIN_REQUESTS"
    done
    set_flag_percent 100 || rollback "Could not verify full feature activation"
  else
    pass_phase shadow 0 "$SHADOW_SECONDS" "$(cfg shadow.min_requests)"
    for i in "${!STEP_WEIGHTS[@]}"; do
      pass_phase weighted "${STEP_WEIGHTS[i]}" "${STEP_MIN_S[i]}" "$MIN_REQUESTS"
    done
    set_route 0 100 0 || rollback "Could not promote with verified Caddy weights"
  fi
  finish promoted "All configured phases met the sample size, progress and SLO burn limits"
}
