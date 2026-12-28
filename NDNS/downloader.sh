#!/bin/bash

set -euo pipefail
set -x


# get from mnt
get_maintained() {
    timeout 30 whois -h whois.ripe.net -- "-i mnt-by $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h whois.radb.net -- "-i mnt-by $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h rr.ntt.net -- "-i mnt-by $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h whois.rogerstelecom.net -- "-i mnt-by $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h whois.bgp.net.br -- "-i mnt-by $1" | rg '^route' | awk '{ print $2; }'
}

# get from Autonomous System
get_routes() {
    timeout 30 whois -h riswhois.ripe.net -- "-i origin $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h whois.radb.net -- "-i origin $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h rr.ntt.net -- "-i origin $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h whois.rogerstelecom.net -- "-i origin $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h whois.bgp.net.br -- "-i origin $1" | rg '^route' | awk '{ print $2; }'
}

get_maintained 'RUIX-MNT' > /tmp/NDNS.txt || echo 'failed'
get_routes 'AS41740' >> /tmp/NDNS.txt || echo 'failed'

# save ipv4
grep -v ':' /tmp/NDNS.txt | grep -v "0.0.0.0" > /tmp/NDNS-ipv4.txt

# save ipv6
grep ':' /tmp/NDNS.txt > /tmp/NDNS-ipv6.txt

# sort & uniq
sort -h /tmp/NDNS-ipv4.txt | uniq > NDNS/ipv4.txt
sort -h /tmp/NDNS-ipv6.txt | uniq > NDNS/ipv6.txt
