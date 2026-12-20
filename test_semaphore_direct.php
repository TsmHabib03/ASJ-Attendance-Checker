<?php
$apiKey = getenv('SMS_API_KEY');
$number = getenv('SMS_TEST_NUMBER');
$sendEnabled = getenv('SMS_TEST_SEND');

if ($sendEnabled !== '1') {
    fwrite(STDERR, "SMS test sending is disabled. Set SMS_TEST_SEND=1 to explicitly enable it.\n");
    exit(1);
}

if (!is_string($apiKey) || trim($apiKey) === '' || !is_string($number) || trim($number) === '') {
    fwrite(STDERR, "SMS_API_KEY and SMS_TEST_NUMBER must be configured in the environment.\n");
    exit(1);
}

$params = [
    'apikey' => $apiKey,
    'number' => trim($number),
    'message' => 'Semaphore configuration test',
    'sendername' => 'ASJ-ATTEND'
];

$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, 'https://api.semaphore.co/api/v4/messages');
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query($params));
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, true);
curl_setopt($ch, CURLOPT_SSL_VERIFYHOST, 2);
curl_setopt($ch, CURLOPT_TIMEOUT, 30);

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
$requestFailed = $response === false;
curl_close($ch);

if ($requestFailed) {
    fwrite(STDERR, "SMS request failed. Check the server's network and TLS configuration.\n");
    exit(1);
}

echo "SMS request completed with HTTP status {$httpCode}.\n";
