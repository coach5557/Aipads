# Play or pause Spotify and Brave (YouTube) through Windows' media controls.
# Apps are given and reported as a number: 1 = Spotify, 2 = Brave, 3 = both.
#   status      exit code 100 + playing apps + 10 * apps that have something loaded
#   play  -Apps n    exit code 0 if it worked
#   pause -Apps n    exit code 0 if it worked
param([ValidateSet('status', 'play', 'pause')][string]$Action = 'status', [int]$Apps = 0)
$ErrorActionPreference = 'Stop'

try {
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
    function Wait-Result($operation, $type) { $task = $asTask.MakeGenericMethod($type).Invoke($null, @($operation)); $task.Wait() | Out-Null; $task.Result }
    $managerType = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager,Windows.Media.Control,ContentType=WindowsRuntime]
    $manager = Wait-Result $managerType::RequestAsync() $managerType

    $playing = 0
    $loaded = 0
    $failed = 0
    foreach ($session in $manager.GetSessions()) {
        $bit = if ($session.SourceAppUserModelId -like '*Spotify*') { 1 } elseif ($session.SourceAppUserModelId -like '*Brave*') { 2 } else { 0 }
        if (-not $bit) { continue }
        $isPlaying = "$($session.GetPlaybackInfo().PlaybackStatus)" -eq 'Playing'
        $loaded = $loaded -bor $bit
        if ($isPlaying) { $playing = $playing -bor $bit }
        if ($Action -ne 'status' -and ($Apps -band $bit) -and ($isPlaying -ne ($Action -eq 'play'))) {
            $operation = if ($Action -eq 'play') { $session.TryPlayAsync() } else { $session.TryPauseAsync() }
            if (-not (Wait-Result $operation ([bool]))) { $failed = 1 }
        }
    }
    if ($Action -eq 'status') { exit (100 + $playing + 10 * $loaded) }
    exit $failed
}
catch { exit 1 }
