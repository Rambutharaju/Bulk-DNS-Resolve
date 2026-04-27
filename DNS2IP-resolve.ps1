<#
================================================================================
Script Name  : DNS to IP Lookup Report Generator
Author       : Ramanjaneyulu Butharaju (@RamB)
Description  :
    This PowerShell script resolves a list of DNS hostnames into their
    corresponding IP addresses and generates an HTML report.

    It queries DNS records using Resolve-DnsName, extracts IPv4 (A) records,
    and handles failures gracefully by marking unresolved entries.

Features     :
    - Bulk DNS resolution for multiple hostnames
    - Extracts IPv4 (A record) addresses
    - Handles DNS resolution failures gracefully
    - Generates structured HTML report
    - Clean and simple table format for easy viewing

Output       :
    - HTML report containing DNS-to-IP mapping
    - Includes DNS Name and resolved IP Address

Usage        :
    - Update the list of DNS names as required
    - Run the script in PowerShell
    - Open the generated HTML file in a browser

Requirements :
    - Windows OS
    - PowerShell with Resolve-DnsName cmdlet available
    - Network/DNS access to resolve hostnames

================================================================================
#>


# Define a list of DNS names
$dnsNames = @(
"prn2.in.company.com",
"prn1.in.company.com",
"prn3.in.company.com"
)

# Initialize an array to hold the results
$results = @()

# Loop through each DNS name and resolve its IP addresses
foreach ($dnsName in $dnsNames) {
    try {
        # Resolve the DNS name
        $result = Resolve-DnsName -Name $dnsName -ErrorAction Stop
        
        # Prepare results
        foreach ($entry in $result) {
            if ($entry.QueryType -eq "A") {
                $results += [PSCustomObject]@{
                    DNSName    = $dnsName
                    IPAddress  = $entry.IPAddress
                }
            }
        }
    } catch {
        $results += [PSCustomObject]@{
            DNSName    = $dnsName
            IPAddress  = "Failed to resolve"
        }
    }
}

# Generate HTML table
$html = @"
<!DOCTYPE html>
<html>
<head>
    <title>DNS to IP Address Lookup</title>
    <style>
        table {
            width: 100%;
            border-collapse: collapse;
        }
        table, th, td {
            border: 1px solid black;
        }
        th, td {
            padding: 8px;
            text-align: left;
        }
        th {
            background-color: #f2f2f2;
        }
        h1 {
            font-family: Arial, sans-serif;
        }
    </style>
</head>
<body>
    <h1>DNS to IP Address Lookup Results</h1>
    <table>
        <tr>
            <th>DNS Name</th>
            <th>IP Address</th>
        </tr>
"@

# Add rows to the table
foreach ($result in $results) {
    $html += "<tr><td>$($result.DNSName)</td><td>$($result.IPAddress)</td></tr>`n"
}

# Close the HTML tags
$html += @"
    </table>
</body>
</html>
"@

# Define the output file path
$outputFile = "C:\dsns_lookup_results.html"

# Save the HTML to a file
$html | Out-File -FilePath $outputFile -Encoding utf8

Write-Host "HTML report generated: $outputFile"