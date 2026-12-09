cls=0
trigger=0
js=0
inne=0

while IFS= read -r linia || [[ -n "$linia" ]]; do
    [[ -z "$linia" ]] && continue

    case "$linia" in
        *.cls)      ((cls++)) ;;
        *.trigger)  ((trigger++)) ;;
        *.js)       ((js++)) ;;
        *)          ((inne++)) ;;
    esac
done < pliki.txt

echo "cls: $cls"
echo "trigger: $trigger"
echo "js: $js"
echo "inne: $inne"
