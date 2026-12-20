<?php
/**
 * SMS Gateway Configuration for AttendEase v3.0
 * Configure your SMS provider settings here
 * 
 * Supported providers:
 * - Semaphore (Philippines)
 * - Twilio (International)
 * - Nexmo/Vonage (International)
 * - Custom API
 * 
 * @package AttendEase
 * @version 3.0
 */

return [
    // =========================================================================
    // GENERAL SMS SETTINGS
    // =========================================================================
    
    'enabled' => filter_var(getenv('SMS_ENABLED') ?: 'true', FILTER_VALIDATE_BOOLEAN),
    'provider' => getenv('SMS_PROVIDER') ?: 'custom',
    
    'semaphore' => [
        'api_url' => 'https://api.semaphore.co/api/v4/messages',
        'sender_name' => getenv('SMS_SENDER_NAME') ?: 'ASJ-ATTEND',
    ],

    'twilio' => [
        'account_sid' => getenv('TWILIO_ACCOUNT_SID') ?: '',
        'auth_token' => getenv('TWILIO_AUTH_TOKEN') ?: '',
        'from_number' => getenv('TWILIO_FROM_NUMBER') ?: '',
    ],

    'vonage' => [
        'api_key' => getenv('VONAGE_API_KEY') ?: '',
        'api_secret' => getenv('VONAGE_API_SECRET') ?: '',
        'from_name' => getenv('VONAGE_FROM_NAME') ?: 'ASJ-ATTEND',
    ],

    'custom' => [
        'api_url' => getenv('SMS_API_URL') ?: '',
        'api_key' => getenv('SMS_API_KEY') ?: '',
        'method' => 'POST',
        'headers' => [
            'Content-Type: application/json',
        ],
        // Parameter mapping - maps our fields to the API's expected fields
        // Adjust these to match your Android App's API requirements
        'param_mapping' => [
            'to' => 'phone',       // Most apps use 'phone' or 'number'
            'message' => 'message', // Most apps use 'message'
            'sender' => 'sender',   // Optional
        ],
    ],
    
    // =========================================================================
    // MESSAGE TEMPLATES
    // Available placeholders: {name}, {date}, {time}, {status}, {section}, {school}
    // =========================================================================
    
    'templates' => [
        'late' => [
            'student' => 'LATE NOTICE: {name} arrived late at {time} on {date}. - {school}',
            'teacher' => 'LATE: {name} (Teacher) arrived late at {time} on {date}. - {school}',
        ],
        'absent' => [
            'student' => 'ABSENT: {name} was marked absent on {date}. Please contact the school if incorrect. - {school}',
            'teacher' => 'ABSENT: {name} (Teacher) was marked absent on {date}. - {school}',
        ],
        'time_in' => [
            'student' => '{name} arrived at school at {time} on {date}. - {school}',
            'teacher' => '{name} (Teacher) checked in at {time} on {date}. - {school}',
        ],
        'time_out' => [
            'student' => '{name} left school at {time} on {date}. - {school}',
            'teacher' => '{name} (Teacher) checked out at {time} on {date}. - {school}',
        ],
        'behavior_alert' => [
            'frequent_late' => 'ATTENTION: {name} has been frequently late ({count} times this week). Please contact the guidance office. - {school}',
            'consecutive_absence' => 'ATTENTION: {name} has been absent for {count} consecutive days. Please contact the school. - {school}',
        ],
    ],
    
    // =========================================================================
    // SCHOOL INFORMATION (Used in templates)
    // =========================================================================
    
    'school' => [
        'name' => 'Academy of St. Joseph Claveria',
        'short_name' => 'ASJ',
        'contact' => '(078) 123-4567',
    ],
];
