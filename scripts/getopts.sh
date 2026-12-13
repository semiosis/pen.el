#!/bin/bash
export TTY

set -o pipefail

# Example:
# getopts.sh "vh:s:" -h yo -v -s hi
# gop "vh:s:" -h yo -vs hi sup

optstring="$1"
shift

fargs=()
nargs=0
while getopts "$optstring" arg; do
    if test "$arg" = ?; then
        exit 1
    fi

    if printf -- "%s\n" "$optstring" | grep -q "${arg}:"; then
        fargs+=("-$arg" "$OPTARG")
        nargs=$((nargs+2))
    else
        fargs+=("-$arg")
        nargs=$((nargs+1))
    fi
    # echo "$arg"
    # echo "$OPTARG" # val
    # echo "{$arg} {$OPTARG} {$name} {$OPTIND}"
done

shift "$(( OPTIND - 1 ))"

cmd "${fargs[@]}" "$@"
