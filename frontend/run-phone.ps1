param(
    [string]$DeviceId
)

$flutterArgs = @(
    'run',
    '--dart-define=API_GATEWAY_URL=http://127.0.0.1:3000'
)

if ($DeviceId) {
    & adb -s $DeviceId reverse tcp:3000 tcp:3000
    $flutterArgs += @('-d', $DeviceId)
} else {
    & adb reverse tcp:3000 tcp:3000
}

if ($LASTEXITCODE -ne 0) {
    throw 'Could not create the USB connection to the API gateway. Check that USB debugging is enabled.'
}

& flutter @flutterArgs
