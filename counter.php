<?php
/**
 * KI5IZA Visit Counter
 * Increments a flat-file counter and returns the current count as plain text.
 * Called via fetch() from index.html.
 */

header('Content-Type: text/plain');
header('Cache-Control: no-store');

define('COUNTER_FILE', __DIR__ . '/data/counter.txt');

// Initialize file if it doesn't exist
if (!file_exists(COUNTER_FILE)) {
    file_put_contents(COUNTER_FILE, '0');
}

// Use a lock to prevent race conditions with concurrent requests
$fp = fopen(COUNTER_FILE, 'r+');
if (flock($fp, LOCK_EX)) {
    $count = (int)fread($fp, 20) + 1;
    ftruncate($fp, 0);
    rewind($fp);
    fwrite($fp, $count);
    flock($fp, LOCK_UN);
}
fclose($fp);

echo str_pad($count, 6, '0', STR_PAD_LEFT);
