<?php
// ZUFÉ shopping assistant endpoint. Accepts POST {"message": "..."} (or a
// form field named "message") and replies with JSON built from live store data.
header('Content-Type: application/json; charset=utf-8');

require_once __DIR__ . '/connection.php';
require_once __DIR__ . '/chatbot_lib.php';

$message = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $raw = file_get_contents('php://input');
    $json = json_decode((string) $raw, true);
    if (is_array($json) && isset($json['message'])) {
        $message = (string) $json['message'];
    } elseif (isset($_POST['message'])) {
        $message = (string) $_POST['message'];
    }
}

$message = mb_substr(trim($message), 0, 500);

try {
    $reply = zufe_assistant_reply($con, $message);
} catch (Throwable $e) {
    http_response_code(500);
    $reply = [
        'answer' => 'Sorry, I could not check the store just now. Please try again in a moment, or contact our team.',
        'products' => [],
        'links' => [['label' => 'Contact support', 'url' => 'contact.php']],
        'suggestions' => [],
    ];
}

echo json_encode($reply, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
