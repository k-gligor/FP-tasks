#!/usr/bin/env python3

"""
    Analyzes HTTP request logs from ingress-nginx-controller.
    
    The log format is space-separated with the following fields:
    1. Ingress controller pod name (e.g., ingress-nginx-controller-7b5855865f-7c8b4)
    2. Container name (e.g., controller)
    3. Client IP address (e.g., 193.26.157.208)
    4. - (placeholder)
    5. - (placeholder)
    6. Timestamp [DD/mmm/YYYY:HH:MM:SS +0000] (e.g., [23/Sep/2024:11:22:45 +0000])
    7. HTTP request "METHOD /path HTTP/version" (e.g., "GET /data/wasser/medium/30 HTTP/2.0")
    8. Response code (e.g., 404, 200)
    9. Bytes sent (e.g., 162)
    10. Referer URL
    11. User agent string
    12. Request length
    13. Request time
    14. Upstream name [...]
    15. Alternative backends []
    16. Backend service IP:port (e.g., 10.116.10.193:80) - This is the actual backend pod serving the request
    17. Response length
    18. Request time (upstream)
    19. Response code (upstream)
    20. Trace ID (optional)
    
    This analyzer tracks metrics per BACKEND POD (field 16 - service IP),
    not per ingress controller pod, as the backend pods are what actually
    handle the requests.
    """

import re
import sys
from collections import defaultdict


def parse_line(line):
    """Extract backend IP, path, status code, and bytes from log line."""
    # Regex captures 16 groups ending at backend service IP
    pattern = r'^(\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s+\[([^\]]+)\]\s+"([^"]+)"\s+(\d+)\s+(\d+)\s+"([^"]*)"\s+"([^"]*)"\s+(\d+)\s+([\d.]+)\s+\[([^\]]*)\]\s+\[([^\]]*)\]\s+(\S+)'
    
    match = re.match(pattern, line)
    if not match:
        return None
    
    backend_ip = match.group(16)     # Backend service IP:port (e.g., 10.116.10.193:80)
    http_request = match.group(7)   # Full HTTP request string
    status_code = int(match.group(8))
    bytes_sent = int(match.group(9))
    
    # Extract path from "GET /path HTTP/1.1" format
    path_match = re.search(r'^\S+\s+(\S+)', http_request)
    path = path_match.group(1) if path_match else "UNKNOWN"
    
    return backend_ip, path, status_code, bytes_sent


def format_bytes(num):
    """Convert bytes to human-readable format."""
    for unit in ['B', 'KB', 'MB', 'GB']:
        if num < 1024:
            return f"{num:.2f} {unit}"
        num /= 1024
    return f"{num:.2f} TB"


def analyze_log(filename):
    """Read log file and collect statistics."""
    requests_per_pod = defaultdict(int)
    response_codes = defaultdict(int)
    bytes_per_pod = defaultdict(int)
    unique_paths = set()
    
    processed = 0
    errors = 0
    
    with open(filename, 'r') as f:
        for line_num, line in enumerate(f, 1):
            line = line.strip()
            if not line:
                continue
            
            result = parse_line(line)
            if result:
                backend_ip, path, status, bytes_sent = result
                requests_per_pod[backend_ip] += 1
                response_codes[status] += 1
                bytes_per_pod[backend_ip] += bytes_sent
                unique_paths.add(path)
                processed += 1
            else:
                errors += 1
                print(f"Warning: Couldn't parse line {line_num}", file=sys.stderr)
    
    return requests_per_pod, response_codes, bytes_per_pod, unique_paths, processed, errors


def print_results(requests_per_pod, response_codes, bytes_per_pod, unique_paths, processed):
    """Display analysis results."""
    print("\n" + "="*80)
    print("LOG ANALYSIS RESULTS")
    print("="*80)
    
    # Requests per pod
    print("\n1. REQUESTS PER BACKEND POD:")
    print("-"*80)
    for pod, count in sorted(requests_per_pod.items(), key=lambda x: -x[1]):
        print(f"   {pod}: {count:,} requests")
    
    # Response codes
    print("\n2. RESPONSE CODES:")
    print("-"*80)
    for code in sorted(response_codes.keys()):
        print(f"   {code}: {response_codes[code]:,} times")
    
    # Bytes per pod
    print("\n3. BYTES SENT PER BACKEND POD:")
    print("-"*80)
    for pod, bytes_count in sorted(bytes_per_pod.items(), key=lambda x: -x[1]):
        print(f"   {pod}: {bytes_count:,} bytes ({format_bytes(bytes_count)})")
    
    # Unique paths
    print("\n4. UNIQUE PATHS:")
    print("-"*80)
    print(f"   Total: {len(unique_paths)} unique paths")
    for path in sorted(unique_paths):
        print(f"   - {path}")
    
    # Summary
    print("\n5. SUMMARY:")
    print("-"*80)
    print(f"   Total requests: {processed:,}")
    print(f"   Unique backend pods: {len(requests_per_pod)}")
    print(f"   Total bytes: {format_bytes(sum(bytes_per_pod.values()))}")
    print("="*80 + "\n")


def main():
    if len(sys.argv) < 2:
        print("Usage: python log_analyzer_simple.py <log_file>")
        sys.exit(1)
    
    filename = sys.argv[1]
    
    try:
        print(f"Processing: {filename}")
        requests, codes, bytes_data, paths, processed, errors = analyze_log(filename)
        
        if errors > 0:
            print(f"Processed {processed} lines, skipped {errors} errors\n", file=sys.stderr)
        
        print_results(requests, codes, bytes_data, paths, processed)
        
    except FileNotFoundError:
        print(f"Error: File '{filename}' not found", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
