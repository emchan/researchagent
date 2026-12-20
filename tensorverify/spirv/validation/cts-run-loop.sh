#!/bin/bash
# Full dEQP-VK.compute subset on an ICD. deqp-vk accepts -e exactly ONCE, so
# runner-crashing tests accumulate in ONE comma-joined -e list. Only names that
# look like test cases are ever excluded; rc<128 = completed (Failures kept).
set -u
ICD=${1:-/usr/share/vulkan/icd.d/nvidia_icd.json}
TAG=${2:-nvidia}
export VK_ICD_FILENAMES=$ICD
DEQP=$PWD/cts/build/external/vulkancts/modules/vulkan/deqp-vk
OUTDIR=cts-runs-$TAG; mkdir -p $OUTDIR
$DEQP --deqp-runmode=stdout-caselist -n 'dEQP-VK.compute.*' > $OUTDIR/all-cases.txt 2>/dev/null
echo "total compute cases: $(grep -c '^TEST:' $OUTDIR/all-cases.txt)"
# known runner-crashers on this driver (seeded; more are appended)
EXCL="dEQP-VK.compute.pipeline.64b_indexing.untyped_pointers,dEQP-VK.compute.pipeline.device_group.device_index"
echo "$EXCL" | tr ',' '\n' > $OUTDIR/excluded.txt
for round in $(seq 1 30); do
  echo "ROUND $round (excluded: $(wc -l < $OUTDIR/excluded.txt))"
  ( cd cts/build/external/vulkancts/modules/vulkan && \
    $DEQP -n 'dEQP-VK.compute.*' -e "$EXCL" ) > $OUTDIR/run-$round.log 2>&1
  rc=$?
  echo "  runner exit=$rc"
  if [ $rc -lt 128 ]; then echo "COMPLETED-rc=$rc round=$round"; break; fi
  crashed=$(grep "^Test case 'dEQP" $OUTDIR/run-$round.log | tail -1 | sed -E "s/^Test case '(.*)'\.\.$/\1/")
  if [ -z "$crashed" ] || [ "${crashed#dEQP-}" = "$crashed" ]; then
    echo "  signal death without a identifiable test case (rc=$rc) — stopping"; break
  fi
  echo "  segfault: $crashed"
  echo "$crashed" >> $OUTDIR/excluded.txt
  EXCL="$EXCL,$crashed"
done
echo "LOOP-DONE excluded:"; cat $OUTDIR/excluded.txt
