#!/bin/bash

set -euo pipefail
set -x

# Snapchat: no own announced AS, so collect domains and resolve to IPv4.

DOMAIN_TMP=/tmp/snapchat_domains.txt
IPV4_TMP=/tmp/snapchat-ipv4.txt
rm -f "${DOMAIN_TMP}" "${IPV4_TMP}"
touch "${DOMAIN_TMP}"

normalize_domains() {
    sed 's/#.*//' \
        | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' \
        | sed 's/^DOMAIN-SUFFIX,//; s/^DOMAIN,//' \
        | sed 's/^full://' \
        | sed 's/[[:space:]].*//' \
        | sed 's/ //g' \
        | grep -E '^[A-Za-z0-9.-]+\.[A-Za-z]{2,}$' || true
}

# v2fly/domain-list-community
curl -4fsSL --max-time 90 --retry-delay 3 --retry 5 \
    https://raw.githubusercontent.com/v2fly/domain-list-community/refs/heads/master/data/snap \
    | normalize_domains >> "${DOMAIN_TMP}" || echo 'failed to download v2fly snapchat domains'

# blackmatrix7/ios_rule_script
curl -4fsSL --max-time 90 --retry-delay 3 --retry 5 \
    https://raw.githubusercontent.com/blackmatrix7/ios_rule_script/refs/heads/master/rule/Shadowrocket/Snap/Snap.list \
    | normalize_domains >> "${DOMAIN_TMP}" || echo 'failed to download blackmatrix7 snapchat domains'

# Core domains as fallback if external lists are unavailable
cat >> "${DOMAIN_TMP}" <<'EOF'
sc-cdn.net
sc-gw.com
sc-static.net
snap-dev.net
snap.com
snapads.com
snapchat.com
snapkit.co
impala-media-production.s3.amazonaws.com
EOF

sort -u "${DOMAIN_TMP}" > /tmp/snapchat_domains_sorted.txt
dos2unix /tmp/snapchat_domains_sorted.txt &>/dev/null || true
mv /tmp/snapchat_domains_sorted.txt snapchat/domain.txt

cat snapchat/domain.txt | utils/mdig-bolvan --family=4 --threads=$(nproc) \
    | sed '/[A-Za-z]/d' | sed 's/ //g' | sed '/^0.0.0.0/d' | sed '/^127.0.0.1/d' \
    | sed '/^1.1.1.1/d' | sed '/^8.8.8.8/d' | sed '/^1.0.0.1/d' | sed '/^8.8.4.4/d' \
    | grepcidr -v '0.0.0.0/8' | grepcidr -v '0.0.0.0/32' | grepcidr -v '10.0.0.0/8' \
    | grepcidr -v '100.64.0.0/10' | grepcidr -v '127.0.0.0/8' | grepcidr -v '169.254.0.0/16' \
    | grepcidr -v '172.16.0.0/12' | grepcidr -v '192.0.0.0/24' | grepcidr -v '192.0.0.0/29' \
    | grepcidr -v '192.0.0.170/32' | grepcidr -v '192.0.0.171/32' | grepcidr -v '192.0.2.0/24' \
    | grepcidr -v '192.88.99.0/24' | grepcidr -v '192.88.99.1/32' | grepcidr -v '192.168.0.0/16' \
    | grepcidr -v '198.51.100.0/24' | grepcidr -v '198.18.0.0/15' | grepcidr -v '203.0.113.0/24' \
    | grepcidr -v '224.0.0.0/4' | grepcidr -v '240.0.0.0/4' | grepcidr -v '255.255.255.255/32' \
    > "${IPV4_TMP}"

sort -h "${IPV4_TMP}" | uniq > snapchat/ipv4.txt
rm -f "${DOMAIN_TMP}" "${IPV4_TMP}" /tmp/snapchat_domains_sorted.txt
