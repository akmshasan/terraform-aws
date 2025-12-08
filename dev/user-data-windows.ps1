<powershell>
# Windows Server User Data Script
# Sets up authorized SSH keys for Windows OpenSSH Server

# Function to get instance metadata with retries
function Get-InstanceMetadata {
    param(
        [string]$Path
    )
    
    $retries = 5
    $count = 0
    
    while ($count -lt $retries) {
        try {
            $token = Invoke-RestMethod -Uri "http://169.254.169.254/latest/api/token" `
                -Method PUT `
                -Headers @{"X-aws-ec2-metadata-token-ttl-seconds" = "21600"} `
                -TimeoutSec 2 `
                -ErrorAction SilentlyContinue
            
            if ($token) {
                $result = Invoke-RestMethod -Uri "http://169.254.169.254/latest/meta-data/$Path" `
                    -Headers @{"X-aws-ec2-metadata-token" = $token} `
                    -TimeoutSec 2 `
                    -ErrorAction SilentlyContinue
                
                if ($result) {
                    return $result
                }
            }
        }
        catch {
            # Silently retry
        }
        
        $count++
        Start-Sleep -Seconds 2
    }
    
    return $null
}

# Get instance information and tag with AZ
$instanceId = Get-InstanceMetadata -Path "instance-id"
$az = Get-InstanceMetadata -Path "placement/availability-zone"
$region = Get-InstanceMetadata -Path "placement/region"

# Extract AZ suffix (e.g., us-west-2a -> 2a)
if ($az -match '(\d[a-z])$') {
    $azSuffix = $matches[1]
    
    # Tag the instance with AZ-specific name
    if ($instanceId -and $region -and $azSuffix) {
        try {
            aws ec2 create-tags `
                --region $region `
                --resources $instanceId `
                --tags "Key=Name,Value=windows-$azSuffix" `
                2>&1 | Out-File -Append C:\user-data.log
        }
        catch {
            Write-Host "Failed to tag instance: $_"
        }
    }
}

# Install OpenSSH Server if not already installed
$opensshFeature = Get-WindowsCapability -Online | Where-Object Name -like 'OpenSSH.Server*'
if ($opensshFeature.State -ne "Installed") {
    Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
}

# Start and configure OpenSSH service
Start-Service sshd
Set-Service -Name sshd -StartupType 'Automatic'

# Configure firewall for SSH (port 22)
if (!(Get-NetFirewallRule -Name "OpenSSH-Server-In-TCP" -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -DisplayName 'OpenSSH Server (sshd)' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22
}

# Create .ssh directory for Administrator
$sshDir = "C:\ProgramData\ssh"
$authKeysFile = "$sshDir\administrators_authorized_keys"

if (!(Test-Path $sshDir)) {
    New-Item -ItemType Directory -Path $sshDir -Force
}

# Add authorized keys
$authorizedKeys = @"
${authorized_keys}
"@

Set-Content -Path $authKeysFile -Value $authorizedKeys -Force

# Set proper permissions on authorized_keys file
# Only SYSTEM and Administrators should have access
$acl = Get-Acl $authKeysFile
$acl.SetAccessRuleProtection($true, $false)
$administratorsRule = New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators","FullControl","Allow")
$systemRule = New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM","FullControl","Allow")
$acl.SetAccessRule($administratorsRule)
$acl.SetAccessRule($systemRule)
Set-Acl $authKeysFile $acl

# Restart SSH service to apply changes
Restart-Service sshd

Write-Host "SSH configuration completed successfully"
</powershell>
