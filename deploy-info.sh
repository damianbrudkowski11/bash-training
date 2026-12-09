log() {
    date +"%F %T"
    echo "Deploy na: $1"
}
log

if [[ -z "$1" ]]; then
    echo "Uzycie: bash deploy-info.sh {org do deployu}"
    exit 1
else
    log "$1"
    exit 0
fi
