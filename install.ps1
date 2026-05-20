$pluginDir = Join-Path $env:USERPROFILE ".gemini\config\plugins\superpowers"
$configDir = Join-Path $env:USERPROFILE ".gemini\config"
$hooksFile = Join-Path $configDir "hooks.json"

Write-Host "Installing Superpowers for Antigravity..."

# 1. Ensure plugin directory exists and clean it
if (Test-Path $pluginDir) {
    Remove-Item -Path $pluginDir -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $pluginDir | Out-Null

# 2. Copy files from repo
$repoDir = $PSScriptRoot
Copy-Item -Path (Join-Path $repoDir "skills") -Destination $pluginDir -Recurse -Force
Copy-Item -Path (Join-Path $repoDir "hooks") -Destination $pluginDir -Recurse -Force
Copy-Item -Path (Join-Path $repoDir "plugin.json") -Destination $pluginDir -Force

# 3. Setup hooks.json
$newHook = @{
    type = "command"
    command = "`"$pluginDir\hooks\run-hook.cmd`" session-start"
    async = $false
}

if (-not (Test-Path $hooksFile)) {
    # Create new hooks.json
    $hooksObj = @{
        hooks = @{
            SessionStart = @(
                @{
                    matcher = "startup|clear|compact"
                    hooks = @($newHook)
                }
            )
        }
    }
    $hooksObj | ConvertTo-Json -Depth 10 | Out-File -FilePath $hooksFile -Encoding utf8
    Write-Host "Created new hooks.json and registered SessionStart hook."
} else {
    # Parse existing hooks.json
    try {
        $content = Get-Content -Raw -Path $hooksFile
        $hooksObj = $content | ConvertFrom-Json
        
        if ($null -eq $hooksObj.hooks) {
            $hooksObj = [ordered]@{ hooks = [ordered]@{} }
        }
        if ($null -eq $hooksObj.hooks.SessionStart) {
            $hooksObj.hooks | Add-Member -MemberType NoteProperty -Name "SessionStart" -Value @()
        }
        
        # Check if already registered
        $alreadyRegistered = $false
        $matcherGroup = $null
        foreach ($group in $hooksObj.hooks.SessionStart) {
            if ($group.matcher -eq "startup|clear|compact") {
                $matcherGroup = $group
                foreach ($h in $group.hooks) {
                    if ($h.command -like "*run-hook.cmd*session-start*") {
                        $alreadyRegistered = $true
                        break
                    }
                }
            }
        }
        
        if (-not $alreadyRegistered) {
            if ($null -eq $matcherGroup) {
                # Create group
                $newGroup = [ordered]@{
                    matcher = "startup|clear|compact"
                    hooks = @($newHook)
                }
                $sessionStartList = [System.Collections.ArrayList]@($hooksObj.hooks.SessionStart)
                $sessionStartList.Add($newGroup) | Out-Null
                $hooksObj.hooks.SessionStart = $sessionStartList
            } else {
                # Add to existing group
                $hooksList = [System.Collections.ArrayList]@($matcherGroup.hooks)
                $hooksList.Add($newHook) | Out-Null
                $matcherGroup.hooks = $hooksList
            }
            $hooksObj | ConvertTo-Json -Depth 10 | Out-File -FilePath $hooksFile -Encoding utf8
            Write-Host "Registered SessionStart hook in existing hooks.json."
        } else {
            Write-Host "SessionStart hook already registered."
        }
    } catch {
        Write-Error "Failed to update hooks.json: $_"
    }
}
Write-Host "Installation completed successfully!"
