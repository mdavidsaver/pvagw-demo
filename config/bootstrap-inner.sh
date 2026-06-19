#!/bin/sh
set -e -x

trap "echo $0 error" QUIT TERM INT

for user in gw bl
do
    [ -f /persist/$user/ready ] && continue
    echo "Bootstrap user $user"

    EPICS_PVA_TLS_KEYCHAIN="/persist/$user/secret.p12" \
    authnstd -u ioc --cert-pv-prefix ACC -n $user

    certpv=`pvxcert --status-pv -f /persist/$user/secret.p12`
    echo "$user status PV: $certpv"

    EPICS_PVA_TLS_KEYCHAIN=/persist/cms/config/pva/1.5/admin.p12 \
    pvxcert --approve "$certpv"

    chown -R $user /persist/$user

    touch /persist/$user/ready
done

trap "" QUIT TERM INT
echo "$0 complete"
