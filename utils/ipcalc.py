import ipaddress
import sys

def range_to_cidr(start, end):
    start = ipaddress.IPv4Address(start)
    end = ipaddress.IPv4Address(end)
    network = ipaddress.summarize_address_range(start, end)

    return [str(net) for net in network]

if __name__ == "__main__":
    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        parts = line.split()
        if len(parts) != 2:
            print(f"ipcalc: skip malformed line: {line!r}", file=sys.stderr)
            continue
        start, end = parts
        try:
            result = range_to_cidr(start, end)
        except (ValueError, ipaddress.AddressValueError) as e:
            print(f"ipcalc: skip {start} {end}: {e}", file=sys.stderr)
            continue
        for net in result:
            print(net)
