#!/bin/bash


set -euo pipefail
set -x


# get from Autonomous System
get_routes() {
    timeout 30 whois -h riswhois.ripe.net -- "-i origin $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h whois.radb.net -- "-i origin $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h rr.ntt.net -- "-i origin $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h whois.rogerstelecom.net -- "-i origin $1" | rg '^route' | awk '{ print $2; }'
    timeout 30 whois -h whois.bgp.net.br -- "-i origin $1" | rg '^route' | awk '{ print $2; }'
}


python utils/arin-org.py ZEITI >> /tmp/vercel.txt

# save ipv4
grep -v ':' /tmp/vercel.txt > /tmp/vercel-ipv4.txt


# sort & uniq
sort -h /tmp/vercel-ipv4.txt | uniq > vercel/ipv4.txt
