# HTTP Request Log Analyzer

A simple, lightweight Python tool for analyzing ingress-nginx-controller HTTP request logs. Extracts key metrics to help SRE teams monitor traffic patterns and backend pod distribution.

## Overview

This analyzer processes space-separated log files from Kubernetes ingress-nginx-controller pods and provides insights into:

- **Request distribution** across backend pods (by service IP)
- **HTTP response code patterns**
- **Bandwidth usage** per backend pod
- **API endpoint usage** patterns

**Important:** The tool tracks metrics per **backend service pod** (identified by their IP addresses like 10.116.x.x:80), not per ingress controller pod. This provides visibility into how traffic is distributed across the actual application pods handling requests.

## Features

- **Request Analytics**: Count total requests per backend pod
- **Response Code Analysis**: Summary of HTTP status codes
- **Bandwidth Tracking**: Calculate total bytes sent by each backend pod
- **Path Discovery**: List all unique request paths
- **Error Handling**: Gracefully handles malformed log lines
- **Backend Pod Focus**: Tracks actual application pods, not just ingress layer
- **Lightweight**: no external dependencies

## Requirements

- Python 3.6 or higher
- No external dependencies (uses only Python standard library: `re`, `collections`, `sys`)

## Installation

No installation required! Just download the script and ensure you have Python 3.6+:

```bash
python3 --version
```

Make it executable (optional):
```bash
chmod +x log_analyzer_simple.py
```

## Usage

### Basic Usage

```bash
python3 log_analyzer_simple.py <path_to_log_file>
```

or if executable:

```bash
./log_analyzer_simple.py <path_to_log_file>
```

Example:
```bash
python3 log_analyzer_simple.py fp-sre-challenge.log
```

### Output to File

```bash
python3 log_analyzer_simple.py fp-sre-challenge.log > analysis_report.txt
```

## Output Format

The output includes five clear sections:

```
================================================================================
LOG ANALYSIS RESULTS
================================================================================

1. REQUESTS PER BACKEND POD:
--------------------------------------------------------------------------------
   10.116.10.193:80: 5 requests
   10.116.0.189:80: 5 requests
   10.116.10.194:80: 4 requests
   ...

2. RESPONSE CODES:
--------------------------------------------------------------------------------
   200: 33 times
   404: 42 times

3. BYTES SENT PER BACKEND POD:
--------------------------------------------------------------------------------
   10.116.10.193:80: 1,234,567 bytes (1.18 MB)
   10.116.0.189:80: 987,654 bytes (964.50 KB)
   ...

4. UNIQUE PATHS:
--------------------------------------------------------------------------------
   Total: 45 unique paths
   - /data/spirituosen/aperitif/19
   - /data/wasser/medium/30
   ...

5. SUMMARY:
--------------------------------------------------------------------------------
   Total requests: 75
   Unique backend pods: 39
   Total bytes: 5.69 MB
```

## Log Format

The analyzer expects logs in the following space-separated format:

```
<pod_name> <container_name> <ip_address> - - [<timestamp>] "<method> <path> <protocol>" <response_code> <bytes_sent> "<referer>" "<user_agent>" <request_length> <request_time> [<upstream>] [] <service_ip> <response_length> <upstream_time> <upstream_code> <trace_id>
```

### Complete Field Breakdown

| Position | Field | Description | Example | Used by Analyzer |
|----------|-------|-------------|---------|------------------|
| 1 | Ingress Pod | Ingress controller pod name | `ingress-nginx-controller-7b5855865f-7c8b4` | No (frontend only) |
| 2 | Container | Container name in the pod | `controller` | No |
| 3 | Client IP | IP address of the client making the request | `193.26.157.208` | No |
| 4 | Remote User | Remote user (usually `-`) | `-` | No |
| 5 | Auth User | Authenticated user (usually `-`) | `-` | No |
| 6 | Timestamp | Request timestamp with timezone | `[23/Sep/2024:11:22:45 +0000]` | No (not yet) |
| 7 | HTTP Request | Full HTTP request line | `"GET /data/wasser/medium/30 HTTP/2.0"` | ✅ Yes (extract path) |
| 8 | Response Code | HTTP status code returned | `404`, `200` | ✅ Yes |
| 9 | Bytes Sent | Response size in bytes | `162` | ✅ Yes |
| 10 | Referer | HTTP referer header | `"https://www.flaschenpost.de"` | No |
| 11 | User Agent | Client user agent string | `"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_13_6)..."` | No |
| 12 | Request Length | Size of request in bytes | `416` | No |
| 13 | Request Time | Time to process request (seconds) | `0.009` | No |
| 14 | Upstream | Kubernetes service name | `[webshop-b2c-external-app-webshop-b2c-external-app-80]` | No |
| 15 | Alt Backends | Alternative backend list (usually empty) | `[]` | No |
| 16 | **Backend Pod IP** | **IP:port of backend pod serving request** | `10.116.10.193:80` | ✅ **Yes (primary metric)** |
| 17 | Response Length | Upstream response size | `173` | No |
| 18 | Upstream Time | Time backend took to respond | `0.009` | No |
| 19 | Upstream Code | Response code from backend | `404` | No |
| 20 | Trace ID | Request tracing identifier (optional) | `3a44e6291f19ea70290526e09c4e54d2` | No |

**Key Point:** The analyzer focuses on **field 16 (Backend Pod IP)** as this represents the actual application pod that handled the request, providing insights into backend load distribution.

### Example Log Line Annotated

```
ingress-nginx-controller-7b5855865f-7c8b4    ← [1] Ingress pod (frontend)
controller                                    ← [2] Container name
193.26.157.208                                ← [3] Client IP
- -                                           ← [4-5] Placeholders
[23/Sep/2024:11:22:45 +0000]                  ← [6] Timestamp
"GET /data/wasser/medium/30 HTTP/2.0"         ← [7] HTTP request (path extracted)
404                                           ← [8] Response code (tracked)
162                                           ← [9] Bytes sent (tracked)
"https://www.flaschenpost.de"                 ← [10] Referer
"Mozilla/5.0 (Macintosh; ...)"                ← [11] User agent
416                                           ← [12] Request length
0.009                                         ← [13] Request time
[webshop-b2c-external-app-webshop-b2c-...]    ← [14] Upstream service
[]                                            ← [15] Alt backends
10.116.10.193:80                              ← [16] Backend pod IP (tracked!)
173                                           ← [17] Response length
0.009                                         ← [18] Upstream time
404                                           ← [19] Upstream code
3a44e6291f19ea70290526e09c4e54d2              ← [20] Trace ID
```

## Use Cases

### SRE Monitoring

```bash
# Daily analysis
python3 log_analyzer_simple.py /var/log/ingress/$(date +%Y-%m-%d).log

# Compare traffic across multiple days
for log in /var/log/ingress/*.log; do
    echo "=== Analyzing $log ==="
    python3 log_analyzer_simple.py "$log"
done
```

### Incident Analysis

```bash
# Analyze logs during an incident window
grep "23/Sep/2024:11:2[2-3]" full.log > incident_window.log
python3 log_analyzer_simple.py incident_window.log
```

### Load Balancing Verification

Check if requests are evenly distributed across backend pods:
```bash
python3 log_analyzer_simple.py prod.log | grep -A 20 "REQUESTS PER BACKEND POD"
```

## Error Handling

The analyzer includes robust error handling:

- **Malformed lines**: Logged as warnings to stderr, processing continues
- **Missing files**: Clear error message with exit code 1
- **Empty logs**: Successfully processes with zero statistics

Example warning output:
```
Warning: Couldn't parse line 42
```

## Code Structure

- **`parse_line(line)`**: Extracts backend IP, path, status code, and bytes from a log line
- **`format_bytes(num)`**: Converts bytes to human-readable format (KB, MB, GB)
- **`analyze_log(filename)`**: Reads file and collects all statistics
- **`print_results(...)`**: Displays formatted analysis results
- **`main()`**: Handles command-line arguments and orchestrates execution

## Performance

- **Memory efficient**: Processes logs line-by-line (streaming)
- **Fast**: Handles large log files efficiently
- **Scalability**: Can handle multi-GB log files

## Limitations

- Only supports the specific ingress-nginx-controller log format
- Assumes space-separated fields (not tab-separated)
- Limited to local file processing (no remote log streaming)
- No real-time monitoring capabilities

## Troubleshooting

### Issue: "Permission denied"
```bash
# Make script executable
chmod +x log_analyzer_simple.py
./log_analyzer_simple.py your_log.log
```

### Issue: "Module not found"
Ensure you're using Python 3.6+:
```bash
python3 --version
```

### Issue: High error count
Check your log format matches the expected structure:
```bash
head -1 your_log.log
```

The script expects 20 space-separated fields with quotes around certain fields (HTTP request, referer, user agent).