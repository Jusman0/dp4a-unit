#!/usr/bin/env bash
# Place and route both versions on an iCE40 HX8K; max clock for three placement seeds.
# Needs yosys and nextpnr-ice40. Run from the repo root:  bash synth/timing.sh
# Other builds, e.g. YoWASP (pip):
#   YOSYS=yowasp-yosys NEXTPNR=yowasp-nextpnr-ice40 bash synth/timing.sh
# Parses with sed, not grep -P (absent on macOS).
set -e
YOSYS=${YOSYS:-yosys}
NEXTPNR=${NEXTPNR:-nextpnr-ice40}
mkdir -p sim

# results can differ between tool versions
$YOSYS -V
$NEXTPNR --version

for top in dp4a_1stage dp4a_2stage; do
  $YOSYS -q -p "read_verilog rtl/int8_mul.v rtl/dp4a.v rtl/dp4a_pipe.v synth/timing_wrappers.v; \
               synth_ice40 -top $top -json sim/$top.json"
  for seed in 1 2 3; do
    # nextpnr fails a seed that misses 50 MHz; report every seed with its exit code
    rm -f sim/${top}_s$seed.log        # never report an old run's number
    status=0
    $NEXTPNR --hx8k --package ct256 --json sim/$top.json --seed $seed \
      --freq 50 --quiet --log sim/${top}_s$seed.log || status=$?
    # the last "Max frequency" line is the post-route result, e.g.
    #   Info: Max frequency for clock '...': 88.50 MHz (PASS at 50.00 MHz)
    result=$(sed -n "s/.*Max frequency for clock '[^']*': //p" sim/${top}_s$seed.log | tail -1)
    if [ -z "$result" ]; then
      echo "$top seed $seed: no max frequency in sim/${top}_s$seed.log (nextpnr exit $status)"
      exit 1
    fi
    echo "$top seed $seed: $result  (nextpnr exit $status)"
  done
done
