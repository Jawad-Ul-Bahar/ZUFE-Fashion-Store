<?php
/**
 * ZUFÉ shopping assistant smoke test (command line).
 *
 * Run after importing database/schema.sql:
 *   php tests/chatbot_test.php
 * Exits 0 when every check passes, 1 otherwise.
 */

require_once __DIR__ . '/../connection.php';
require_once __DIR__ . '/../chatbot_lib.php';

$failures = 0;
function check(string $label, bool $ok, string $detail = ''): void
{
    global $failures;
    echo ($ok ? 'PASS' : 'FAIL') . "  $label" . ($detail !== '' ? " — $detail" : '') . PHP_EOL;
    if (!$ok) {
        $failures++;
    }
}

// 1. Live product price
$reply = zufe_assistant_reply($con, 'What is the price of The Rebel Tee?');
check('product price answer', strpos($reply['answer'], 'The Rebel Tee') !== false
    && strpos($reply['answer'], 'Rs.') !== false, $reply['answer']);
check('product card returned', count($reply['products']) >= 1
    && $reply['products'][0]['url'] === 'product-detail.php?id=' . $reply['products'][0]['id']);

// 2. Live delivery charges
$reply = zufe_assistant_reply($con, 'What are the delivery charges?');
check('delivery answer lists areas', strpos($reply['answer'], 'Delivery charges') !== false
    && strpos($reply['answer'], 'Rs.') !== false, $reply['answer']);

// 3. Returns policy (14 days)
$reply = zufe_assistant_reply($con, 'What is your return policy?');
check('returns answer', strpos($reply['answer'], '14 days') !== false, $reply['answer']);

// 4. Catalogue
$reply = zufe_assistant_reply($con, 'Show me all products');
check('catalogue lists products', count($reply['products']) >= 1, count($reply['products']) . ' products');

// 5. Honest fallback (no invented facts)
$reply = zufe_assistant_reply($con, 'Do you sell shoes in size 42 with a lifetime warranty?');
check('honest fallback', strpos($reply['answer'], 'do not have that information') !== false, $reply['answer']);

echo $failures === 0 ? PHP_EOL . 'All checks passed.' . PHP_EOL : PHP_EOL . "$failures check(s) failed." . PHP_EOL;
exit($failures === 0 ? 0 : 1);
