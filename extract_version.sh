BRANCH="release/3.4.1"
version="${BRANCH#*/}"
echo $version
echo "${version//./_}"
echo "${version//./}"
