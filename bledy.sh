grep ERROR deploy.log
count=$(grep -c ERROR deploy.log)
echo $count
if [[ "$count" -gt 0 ]]; then
    exit 1
else
    exit 0
fi