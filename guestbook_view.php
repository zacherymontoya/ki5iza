<?php
/**
 * KI5IZA Guestbook - Dynamic view page
 * Reads entries from JSON and renders them
 */

define('GB_FILE', __DIR__ . '/data/guestbook.json');

$entries = [];
if (file_exists(GB_FILE)) {
    $entries = json_decode(file_get_contents(GB_FILE), true) ?? [];
}
?>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>KI5IZA - Guestbook</title>
    <link rel="stylesheet" type="text/css" href="style.css">
    <style>
        .gb-entry { border:1px solid #004400; padding:8px; margin-bottom:10px; background-color:#000022; }
        .gb-meta  { color:#FFFF00; font-size:11px; border-bottom:1px dashed #004400; padding-bottom:4px; margin-bottom:6px; }
        .gb-message { color:#CCFFCC; font-size:13px; }
        .gb-form input[type="text"], .gb-form textarea {
            background-color:#000022; color:#00FF00; border:1px solid #00FF00;
            font-family:"Courier New",Courier,monospace; font-size:13px; padding:4px; width:98%;
        }
        .gb-form input[type="submit"] {
            background-color:#003300; color:#00FF00; border:2px solid #00FF00;
            font-family:"Courier New",Courier,monospace; font-size:13px; font-weight:bold;
            padding:6px 16px; cursor:pointer; margin-top:6px;
        }
        .gb-form input[type="submit"]:hover { background-color:#00FF00; color:#000000; }
        .gb-form label { color:#FFFF00; font-size:12px; display:block; margin-top:8px; margin-bottom:2px; }
    </style>
</head>
<body>

<marquee behavior="scroll" direction="left">
    *** KI5IZA GUESTBOOK *** SIGN IN AND SAY HELLO *** 73 TO ALL VISITORS ***
</marquee>

<table id="main-table" cellpadding="0" cellspacing="0">
    <tr>
        <td colspan="2" id="header">
            <h1>KI5IZA</h1>
            <h2>:: GUESTBOOK ::</h2>
        </td>
    </tr>
    <tr>
        <td colspan="2" id="navbar">
            <a href="index.html">[ HOME ]</a>
            <a href="about.html">[ ABOUT ]</a>
            <a href="logbook.html">[ LOGBOOK ]</a>
            <a href="qsl.html">[ QSL INFO ]</a>
            <a href="equipment.html">[ EQUIPMENT ]</a>
            <a href="contests.html">[ CONTESTS ]</a>
            <a href="morse.html">[ MORSE ]</a>
            <a href="guestbook_view.php">[ GUESTBOOK ]</a>
            <a href="links.html">[ LINKS ]</a>
        </td>
    </tr>
    <tr>
        <td id="sidebar">
            <h3>Guestbook</h3>
            <ul>
                <li><a href="#">Sign the book!</a></li>
                <li><a href="#">All visitors welcome</a></li>
                <li><a href="#">Hams &amp; SWLs</a></li>
            </ul>
            <br>
            <h3>Band Conditions</h3>
            <a href="https://www.hamqsl.com/solar.html" target="_blank">
                <img src="https://www.hamqsl.com/solar101vhf.php" alt="Solar-Terrestrial Data" style="width:100%; border:1px solid #00FF00;">
            </a>
        </td>
        <td id="main-content">

            <div class="section-box">
                <div class="box-title">&#187; Sign the Guestbook</div>
                <div class="box-content">
                    <?php if (isset($_GET['error'])): ?>
                        <p style="color:#FF0000; font-weight:bold;">&#9888; Please fill in callsign and message fields.</p>
                    <?php endif; ?>
                    <form class="gb-form" action="guestbook.php" method="post">
                        <label for="gb_callsign">Callsign (or Name):</label>
                        <input type="text" id="gb_callsign" name="callsign" maxlength="20" placeholder="e.g. W1AW">
                        <label for="gb_qth">QTH / Location:</label>
                        <input type="text" id="gb_qth" name="qth" maxlength="60" placeholder="e.g. Newington, CT USA">
                        <label for="gb_email">Email (optional, not displayed):</label>
                        <input type="text" id="gb_email" name="email" maxlength="80" placeholder="your@email.com">
                        <label for="gb_message">Message:</label>
                        <textarea id="gb_message" name="message" rows="4" maxlength="500" placeholder="Say hello, share a band report, or just leave a 73!"></textarea>
                        <input type="text" name="website" style="display:none;" tabindex="-1" autocomplete="off">
                        <input type="submit" value="[ SIGN GUESTBOOK ]">
                    </form>
                </div>
            </div>

            <div class="section-box">
                <div class="box-title">&#187; Guestbook Entries (<?= count($entries) ?>)</div>
                <div class="box-content">
                    <?php if (empty($entries)): ?>
                        <p style="color:#AAFFAA;">No entries yet. Be the first to sign!</p>
                    <?php else: ?>
                        <?php foreach ($entries as $entry): ?>
                            <div class="gb-entry">
                                <div class="gb-meta">
                                    <?= htmlspecialchars($entry['callsign']) ?>
                                    <?php if (!empty($entry['qth'])): ?>
                                        &nbsp;|&nbsp; <?= htmlspecialchars($entry['qth']) ?>
                                    <?php endif; ?>
                                    &nbsp;|&nbsp; <?= htmlspecialchars($entry['date']) ?>
                                </div>
                                <div class="gb-message"><?= htmlspecialchars($entry['message']) ?></div>
                            </div>
                        <?php endforeach; ?>
                    <?php endif; ?>
                </div>
            </div>

        </td>
    </tr>
    <tr>
        <td colspan="2" id="footer">
            <p>&copy; <?= date('Y') ?> KI5IZA.COM &nbsp;|&nbsp; <a href="mailto:zmontoya94@gmail.com">Contact</a></p>
            <p style="font-size:10px;">Best viewed in Internet Explorer 6.0 at 800x600 resolution</p>
        </td>
    </tr>
</table>
</body>
</html>
