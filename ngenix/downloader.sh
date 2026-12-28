#!/bin/bash

#set -euo pipefail
#set -x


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

get_maintained 'CCT-MNT' | sed '/-/d' > /tmp/ngenix.txt || echo 'failed'
get_routes 'AS57363' | sed '/-/d' >> /tmp/ngenix.txt || echo 'failed'

# save ipv4
grep -v ':' /tmp/ngenix.txt | grep -v "0.0.0.0" > /tmp/ngenix-ipv4.txt

# save ipv6
grep ':' /tmp/ngenix.txt > /tmp/ngenix-ipv6.txt

# sort & uniq
sort -h /tmp/ngenix-ipv4.txt | uniq > ngenix/ipv4.txt
sort -h /tmp/ngenix-ipv6.txt | uniq > ngenix/ipv6.txt
