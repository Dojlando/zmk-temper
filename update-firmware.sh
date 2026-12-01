set -e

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
echo "Downloading firmware from run $run_id..."
gh run download "$run_id"
if [ ! -d ./firmware ]; then
  echo "Failed to download firmware!"
  exit 1
fi
echo "Flashing firmware..."
mv firmware/temper_left-nice_nano__zmk-zmk.uf2 /Volumes/NICENANO/
rm -r firmware
echo "Done!"
