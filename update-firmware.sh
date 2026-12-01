set -e

# Usage: ./update-firmware.sh [left|right]   (default: left)
side=${1:-left}
if [ "$side" != "left" ] && [ "$side" != "right" ]; then
  echo "Usage: $0 [left|right]"
  exit 1
fi

run=$(gh run list --branch main --workflow build.yml --limit=1 --json databaseId,status,conclusion \
  --jq '.[0] | "\(.databaseId) \(.status) \(.conclusion)"')
read -r run_id status conclusion <<< "$run"

if [ "$status" != "completed" ] || [ "$conclusion" != "success" ]; then
  echo "The latest build on main has not succeeded (status: $status, conclusion: $conclusion)!"
  exit 1
fi
if [ ! -d /Volumes/NICENANO ]; then
  echo "Nice nano not in flash mode!"
  exit 1
fi
rm -rf firmware  # gh refuses to overwrite files left by an earlier run
echo "Downloading firmware from run $run_id..."
gh run download "$run_id"
if [ ! -d ./firmware ]; then
  echo "Failed to download firmware!"
  exit 1
fi
echo "Flashing $side half..."
# The board reboots as soon as it has the file, so an I/O error here is expected
cp -X "firmware/temper_${side}-nice_nano__zmk-zmk.uf2" /Volumes/NICENANO/ || true
rm -r firmware
echo "Done!"
