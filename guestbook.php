<?php
/**
 * KI5IZA Guestbook Backend
 * Saves entries to a flat JSON file. No database required.
 */

define('GB_FILE', __DIR__ . '/data/guestbook.json');
define('MAX_ENTRIES', 100);

// Redirect back to guestbook on direct access
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: guestbook.html');
    exit;
}

// Honeypot check - bots fill hidden fields
if (!empty($_POST['website'])) {
    header('Location: guestbook.html');
    exit;
}

// Sanitize inputs
function clean($str, $max = 200) {
    return htmlspecialchars(trim(substr($str, 0, $max)), ENT_QUOTES, 'UTF-8');
}

$callsign = clean($_POST['callsign'] ?? 'Anonymous', 20);
$qth      = clean($_POST['qth'] ?? '', 60);
$message  = clean($_POST['message'] ?? '', 500);
$email    = filter_var(trim($_POST['email'] ?? ''), FILTER_VALIDATE_EMAIL);

if (empty($callsign) || empty($message)) {
    header('Location: guestbook.html?error=missing');
    exit;
}

// Load existing entries
$entries = [];
if (file_exists(GB_FILE)) {
    $entries = json_decode(file_get_contents(GB_FILE), true) ?? [];
}

// Prepend new entry
array_unshift($entries, [
    'callsign' => $callsign,
    'qth'      => $qth,
    'message'  => $message,
    'date'     => date('Y-m-d'),
    'ip_hash'  => hash('sha256', $_SERVER['REMOTE_ADDR']) // store hash, not raw IP
]);

// Trim to max entries
$entries = array_slice($entries, 0, MAX_ENTRIES);

// Save
if (!is_dir(dirname(GB_FILE))) {
    mkdir(dirname(GB_FILE), 0750, true);
}
file_put_contents(GB_FILE, json_encode($entries, JSON_PRETTY_PRINT));

header('Location: guestbook_view.php');
exit;
