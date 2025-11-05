<#
This PowerShell script automates the bulk creation of Cisco Meraki group policies in a specified network by reading JSON configuration files from a local folder, 
converting each to a request body, and sending POST requests via the Meraki Dashboard API v1 (using a provided API key and network ID). It logs success or failure
for each file processed.
#>

# Set your Meraki API key and Network ID
$apiKey = ""
$networkId = "[N_##############S]"

# Folder containing all the .json files
$policyFolder = "meraki_group_policies"

# Get all JSON files in the folder
$jsonFiles = Get-ChildItem -Path $policyFolder -Filter *.json

foreach ($file in $jsonFiles) {
    Write-Host "Uploading $($file.Name)..."

    try {
        # Read and prepare the JSON body
        $body = Get-Content $file.FullName -Raw | ConvertFrom-Json | ConvertTo-Json -Depth 10

        # Make the POST request
        $response = Invoke-RestMethod -Uri "https://api.meraki.com/api/v1/networks/$networkId/groupPolicies" `
            -Method Post `
            -Headers @{ "X-Cisco-Meraki-API-Key" = $apiKey } `
            -ContentType "application/json" `
            -Body $body

        Write-Host "Uploaded: $($file.Name)"
    }
    catch {
        Write-Host "Failed to upload: $($file.Name)"
        Write-Host $_.Exception.Message
    }
}