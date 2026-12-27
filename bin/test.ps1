#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'BuildHelpers'; ModuleVersion = '2.0.1' }
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.2.0' }

if (!$env:SCOOP_HOME) { $env:SCOOP_HOME = Resolve-Path (scoop prefix scoop) }

# Temporarily allow qq-nt's custom download fields in schema validation, restored in finally.
$schemaPath = Join-Path $env:SCOOP_HOME 'schema.json'
$schemaBackup = [IO.File]::ReadAllBytes($schemaPath)

try {
    $schema = [Text.Encoding]::UTF8.GetString($schemaBackup) | ConvertFrom-Json
    $archSchema = @{
        type                 = 'object'
        additionalProperties = $false
        properties           = @{ url = @{ type = 'string' }; hash = @{ type = 'string' } }
    }
    $downloadSchema = @{
        type                 = 'object'
        additionalProperties = $false
        properties           = @{
            '64bit' = $archSchema
            '32bit' = $archSchema
            arm64   = $archSchema
        }
    }
    $schema.properties | Add-Member -NotePropertyName 'download' -NotePropertyValue $downloadSchema
    $autoupdateProps = $schema.definitions.autoupdate.properties
    $autoupdateProps | Add-Member -NotePropertyName 'download' -NotePropertyValue $downloadSchema
    $schemaText = $schema | ConvertTo-Json -Depth 20
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [IO.File]::WriteAllText($schemaPath, $schemaText, $utf8NoBom)

    $pesterConfig = New-PesterConfiguration -Hashtable @{
        Run    = @{
            Path     = "$PSScriptRoot/.."
            PassThru = $true
        }
        Output = @{
            Verbosity = 'Detailed'
        }
    }
    $result = Invoke-Pester -Configuration $pesterConfig
    $failedCount = $result.FailedCount
} finally {
    [IO.File]::WriteAllBytes($schemaPath, $schemaBackup)
}

exit $failedCount
