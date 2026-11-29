#!/bin/sh

ids=""
if [ -r /etc/os-release ]; then
    ids=$(. /etc/os-release 2>/dev/null; echo "$ID $ID_LIKE")
fi

case " $ids " in
    *" debian "*|*" ubuntu "*)
        if [ -f /var/run/reboot-required ]; then
            echo 1
        else
            echo 0
        fi
        ;;
    *" rhel "*|*" fedora "*|*" centos "*|*" rocky "*|*" almalinux "*|*" amzn "*)
        if ! command -v needs-restarting >/dev/null 2>&1; then
            echo 2
            exit 0
        fi
        needs-restarting -r >/dev/null 2>&1
        case "$?" in
            0) echo 0 ;;
            1) echo 1 ;;
            *) echo 2 ;;
        esac
        ;;
    *" suse "*)
        if ! command -v zypper >/dev/null 2>&1; then
            echo 2
            exit 0
        fi
        zypper needs-rebooting >/dev/null 2>&1
        case "$?" in
            0) echo 0 ;;
            102) echo 1 ;;
            *) echo 2 ;;
        esac
        ;;
    *" arch "*)
        if [ -d "/usr/lib/modules/$(uname -r)" ]; then
            echo 0
        else
            echo 1
        fi
        ;;
    *)
        echo 2
        ;;
esac
