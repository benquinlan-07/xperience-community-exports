# =============================================================================
# UI Test Runner Script
# =============================================================================
# This script starts the DancingGoat website, runs UI tests against it,
# and then cleans up by stopping the website and restoring the original location.
# =============================================================================

# Store the original location to restore later
$originalLocation = Get-Location

# Configuration
$projectPath = "DancingGoat"
$sourceProjectPath = "..\..\..\src\XperienceCommunity.Exports"
$testProjectPath = "..\..\..\src\XperienceCommunity.Exports.UITests"
$requiresAdminNPM = $true  # Set to $true if the project uses custom admin components and requires the dev server running

try {
    Write-Host "Starting UI test execution..." -ForegroundColor Green
    
    # =============================================================================
    # Step 0: Update Selenium NuGet packages
    # =============================================================================
    Write-Host "Updating Selenium NuGet packages in UITests project..." -ForegroundColor Yellow
    Write-Host "Navigating to test project directory: $testProjectPath" -ForegroundColor Yellow
    Set-Location -Path $testProjectPath
    
    Write-Host "Updating Selenium.* packages..." -ForegroundColor Yellow
    try {
        dotnet list package | Where-Object { $_ -match "Selenium\." } | ForEach-Object {
            if ($_ -match ">\s+(\S+)\s+") {
                $packageName = $matches[1]
                Write-Host "Updating package: $packageName" -ForegroundColor Gray
                dotnet add package $packageName
            }
        }
        Write-Host "✅ Selenium packages updated successfully!" -ForegroundColor Green
    }
    catch {
        Write-Warning "Failed to update Selenium packages: $($_.Exception.Message)"
        Write-Host "Continuing with existing packages..." -ForegroundColor Yellow
    }
    
    # Return to original location
    Set-Location -Path $originalLocation
    
    # =============================================================================
    # Step 1: Start the npm process (if required)
    # =============================================================================
    if ($requiresAdminNPM) {
        Write-Host "Navigating to extension directory: $sourceProjectPath" -ForegroundColor Yellow
        Set-Location -Path $sourceProjectPath
        Set-Location -Path 'Client'
        
        Write-Host "Starting the npm process..." -ForegroundColor Yellow
        $npmProcess = Start-Process -FilePath "cmd.exe" -ArgumentList "/c npm run start" -PassThru
        
        Set-Location -Path $originalLocation
    } else {
        Write-Host "Skipping npm process start (requiresAdminNPM is false)" -ForegroundColor Gray
        $npmProcess = $null
    }
    
    # =============================================================================
    # Step 2: Start the website
    # =============================================================================
    Write-Host "Navigating to project directory: $projectPath" -ForegroundColor Yellow
    Set-Location -Path $projectPath
    
    Write-Host "Starting the website..." -ForegroundColor Yellow
    $websiteProcess = Start-Process -FilePath "dotnet" -ArgumentList "run" -PassThru
    
    Write-Host "Waiting for website to start at https://localhost:53370..." -ForegroundColor Yellow
    $maxAttempts = 60  # Maximum attempts (3 minutes total)
    $attempt = 0
    $websiteReady = $false
    
    while (-not $websiteReady -and $attempt -lt $maxAttempts) {
        $attempt++
        Write-Host "Attempt $attempt of $maxAttempts - Checking if website is ready..." -ForegroundColor Gray
        
        try {
            $response = Invoke-WebRequest -Uri "https://localhost:53370" -Method GET -TimeoutSec 5 -UseBasicParsing
            $statusCode = $response.StatusCode
            Write-Host "Received $statusCode response." -ForegroundColor Green
            if ($statusCode -eq 200) {
                $websiteReady = $true
                Write-Host "Website is ready! Received 200 response." -ForegroundColor Green
            }
        }
        catch {
            Write-Host "Website not ready yet (attempt $attempt): $($_.Exception.Message)" -ForegroundColor Gray
        }
        
        if (-not $websiteReady) {
            Start-Sleep -Seconds 3
        }
    }
    
    if (-not $websiteReady) {
        throw "Website failed to start after $($maxAttempts * 3) seconds"
    }
    
    # =============================================================================
    # Step 3: Run the UI tests
    # =============================================================================
    Write-Host "Navigating to test project directory: $testProjectPath" -ForegroundColor Yellow
    Set-Location -Path "../"
    Set-Location -Path $testProjectPath
    
    # Create test results directory
    $testResultsParentDir = Join-Path $originalLocation "UI-TestResults"
    if (!(Test-Path $testResultsParentDir)) {
        New-Item -ItemType Directory -Path $testResultsParentDir -Force | Out-Null
    }
    
    $timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $testResultsDir = Join-Path $testResultsParentDir $timestamp
    if (!(Test-Path $testResultsDir)) {
        New-Item -ItemType Directory -Path $testResultsDir -Force | Out-Null
    }

    $logFile = Join-Path $testResultsDir "test-output-$timestamp.log"
    $trxFile = Join-Path $testResultsDir "test-results-$timestamp.trx"
    $htmlReport = Join-Path $testResultsDir "test-report-$timestamp.html"
    
    Write-Host "Running UI tests..." -ForegroundColor Yellow
    Write-Host "Test output will be saved to: $logFile" -ForegroundColor Cyan
    Write-Host "Test results will be saved to: $trxFile" -ForegroundColor Cyan
    
    # Run tests with detailed output and multiple result formats
    dotnet test --logger "console;verbosity=detailed" --logger "trx;LogFileName=$trxFile" --logger "html;LogFileName=$htmlReport" *>&1 | Tee-Object -FilePath $logFile
    
    $testExitCode = $LASTEXITCODE
    
    if ($testExitCode -eq 0) {
        Write-Host "✅ UI tests completed successfully!" -ForegroundColor Green
    } else {
        Write-Host "❌ Some tests failed (Exit Code: $testExitCode)" -ForegroundColor Red
        Write-Host "Check the log file for details: $logFile" -ForegroundColor Yellow
    }
    
    Write-Host "📊 Test Results Summary:" -ForegroundColor Cyan
    Write-Host "  - Console Output: $logFile" -ForegroundColor White
    Write-Host "  - TRX Results:    $trxFile" -ForegroundColor White
    Write-Host "  - HTML Report:    $htmlReport" -ForegroundColor White
}
finally {
    # =============================================================================
    # Step 4: Cleanup
    # =============================================================================
    Write-Host "Cleaning up..." -ForegroundColor Yellow
    
    # Stop the npm process (if it was started)
    if ($npmProcess -and !$npmProcess.HasExited) {
        Write-Host "Stopping npm process and child processes (ID: $($npmProcess.Id))..." -ForegroundColor Yellow
        
        # Kill the entire process tree to ensure all child processes are terminated
        try {
            # Use taskkill to forcefully terminate the process tree
            & taskkill /PID $npmProcess.Id /T /F 2>$null
            Write-Host "npm process tree terminated." -ForegroundColor Yellow
        }
        catch {
            # Fallback to PowerShell method if taskkill fails
            try {
                Get-Process -Id $npmProcess.Id -ErrorAction SilentlyContinue | Stop-Process -Force
                Write-Host "npm process stopped using fallback method." -ForegroundColor Yellow
            }
            catch {
                Write-Warning "Could not stop npm process: $_"
            }
        }
    } elseif ($requiresAdminNPM) {
        Write-Host "npm process was not running or already exited." -ForegroundColor Gray
    } else {
        Write-Host "npm process was not started (requiresAdminNPM was false)." -ForegroundColor Gray
    }
    
    # Stop the website process
    if ($websiteProcess -and !$websiteProcess.HasExited) {
        Write-Host "Stopping website process (ID: $($websiteProcess.Id))..." -ForegroundColor Yellow
        Stop-Process -Id $websiteProcess.Id -Force
        Write-Host "Website process stopped." -ForegroundColor Yellow
    }
    
    # Return to the original location
    Write-Host "Returning to original location..." -ForegroundColor Yellow
    Set-Location -Path $originalLocation
    
    Write-Host "Cleanup completed. Script finished successfully!" -ForegroundColor Green
}
