<?php
/**
 * ZUFÉ shopping assistant logic.
 *
 * Answers are built from the live store database (products, categories and
 * delivery_settings) plus the store policies published on shipping.php and
 * returns.php. When the store data does not cover a question, the assistant
 * says so honestly and points the shopper to support instead of guessing.
 */

function zufe_price($price): string
{
    $value = (float) preg_replace('/[^0-9.]/', '', (string) $price);
    return 'Rs. ' . number_format($value, 0);
}

function zufe_product_card(array $row): array
{
    return [
        'id' => (int) $row['id'],
        'name' => $row['name'],
        'price' => zufe_price($row['price']),
        'in_stock' => ((int) $row['qty']) > 0,
        'sizes' => trim((string) ($row['sizes'] ?? '')),
        'colors' => trim((string) ($row['colors'] ?? '')),
        'url' => 'product-detail.php?id=' . (int) $row['id'],
        'image' => !empty($row['image']) ? 'adminpanel3/img/' . $row['image'] : '',
    ];
}

function zufe_all_products(mysqli $con): array
{
    $rows = [];
    $res = mysqli_query($con, 'SELECT id, name, description, price, qty, colors, sizes, image FROM products ORDER BY id ASC');
    if ($res) {
        while ($row = mysqli_fetch_assoc($res)) {
            $rows[] = $row;
        }
    }
    return $rows;
}

function zufe_find_products(mysqli $con, string $message): array
{
    $stop = ['price', 'cost', 'how', 'much', 'what', 'is', 'the', 'of', 'for', 'a', 'an',
        'show', 'me', 'do', 'you', 'have', 'any', 'buy', 'want', 'looking', 'size', 'sizes',
        'color', 'colors', 'colour', 'colours', 'available', 'stock', 'in', 'please', 'tell',
        'about', 'details', 'detail', 'product', 'products', 'item', 'items', 'shop', 'zufe',
        'with', 'and', 'or', 'sell', 'sells', 'that', 'this', 'there', 'your', 'yours'];
    $words = array_filter(
        preg_split('/[^a-z0-9]+/', strtolower($message)),
        function ($w) use ($stop) {
            return strlen($w) > 2 && !in_array($w, $stop, true);
        }
    );
    if (!$words) {
        return [];
    }

    $matches = [];
    foreach (zufe_all_products($con) as $row) {
        $haystack = strtolower($row['name'] . ' ' . $row['description'] . ' ' . $row['colors']);
        $score = 0;
        foreach ($words as $word) {
            if (preg_match('/\b' . preg_quote($word, '/') . '\b/', $haystack)) {
                $score++;
            }
        }
        if ($score > 0) {
            $matches[] = ['score' => $score, 'row' => $row];
        }
    }
    usort($matches, function ($a, $b) {
        return $b['score'] <=> $a['score'];
    });
    // A clearly best match (e.g. "Rebel Tee") should not drag weaker
    // one-word matches ("Tee") into the answer.
    if ($matches && $matches[0]['score'] >= 2) {
        $best = $matches[0]['score'];
        $matches = array_values(array_filter($matches, function ($m) use ($best) {
            return $m['score'] === $best;
        }));
    }
    return array_map(function ($m) {
        return $m['row'];
    }, array_slice($matches, 0, 4));
}

function zufe_delivery_answer(mysqli $con): array
{
    $areas = [];
    $res = mysqli_query($con, 'SELECT area_name, charges FROM delivery_settings ORDER BY charges ASC');
    if ($res) {
        while ($row = mysqli_fetch_assoc($res)) {
            $areas[] = $row['area_name'] . ' — ' . zufe_price($row['charges']);
        }
    }

    if ($areas) {
        $answer = 'Delivery charges depend on your area. Current charges: '
            . implode('; ', $areas) . '. '
            . 'Orders are processed within 1–2 business days, and you receive a tracking link once your parcel is on its way. '
            . 'If your area is not listed, please confirm delivery with our team before ordering.';
    } else {
        $answer = 'Delivery charges are set per area at checkout. Orders are processed within 1–2 business days. '
            . 'Please contact our team to confirm the charge for your area.';
    }

    return [
        'answer' => $answer,
        'products' => [],
        'links' => [['label' => 'Shipping information', 'url' => 'shipping.php']],
        'suggestions' => ['What is your return policy?', 'Show me all products', 'How do I track my order?'],
    ];
}

function zufe_assistant_reply(mysqli $con, string $message): array
{
    $text = trim($message);
    $lower = strtolower($text);

    if ($text === '') {
        return [
            'answer' => 'Ask me about a product price, delivery charges, returns, or tracking your order.',
            'products' => [],
            'links' => [],
            'suggestions' => ['Show me all products', 'What are the delivery charges?', 'What is your return policy?'],
        ];
    }

    // Returns / exchange policy (returns.php: 14 days, original condition).
    if (preg_match('/\b(return|returns|exchange|refund|refunds)\b/', $lower)) {
        return [
            'answer' => 'You can return or exchange an item within 14 days of the delivery date, as long as it is in its '
                . 'original condition and packaging. Once we receive the item, refunds or exchanges are processed promptly. '
                . 'Message our team and we will guide you through it.',
            'products' => [],
            'links' => [
                ['label' => 'Returns & exchanges', 'url' => 'returns.php'],
                ['label' => 'Contact support', 'url' => 'contact.php'],
            ],
            'suggestions' => ['What are the delivery charges?', 'Show me all products'],
        ];
    }

    // Delivery / shipping (live delivery_settings + shipping.php processing time).
    if (preg_match('/\b(delivery|shipping|ship|deliver|charges|charge)\b/', $lower)
        && !preg_match('/\b(price|cost)\b.*\b(tee|polo|collar|shirt)\b/', $lower)) {
        return zufe_delivery_answer($con);
    }

    // Order tracking: the assistant cannot look orders up without the shopper's details.
    if (preg_match('/\b(track|tracking|where is my order|order status)\b/', $lower)) {
        return [
            'answer' => 'You can follow your order from the Track Order page, and a tracking link is also sent once your '
                . 'parcel is on its way. I cannot look up an order from this chat, so please use that page or contact support '
                . 'with your order details.',
            'products' => [],
            'links' => [
                ['label' => 'Track your order', 'url' => 'track_order.php'],
                ['label' => 'Your orders', 'url' => 'your_orders.php'],
            ],
            'suggestions' => ['What are the delivery charges?', 'What is your return policy?'],
        ];
    }

    // Checkout / payment: describe the real flow, do not invent payment methods.
    if (preg_match('/\b(pay|payment|checkout|order|buy)\b/', $lower) && !zufe_find_products($con, $text)) {
        return [
            'answer' => 'To order: open a product, choose your size and colour, add it to the cart, then complete checkout '
                . 'from the cart page with your delivery details. The delivery charge for your area is added at checkout. '
                . 'For anything about payment on a specific order, our team can confirm it for you.',
            'products' => [],
            'links' => [
                ['label' => 'Browse products', 'url' => 'product.php'],
                ['label' => 'View cart', 'url' => 'shoping-cart.php'],
                ['label' => 'Contact support', 'url' => 'contact.php'],
            ],
            'suggestions' => ['Show me all products', 'What are the delivery charges?'],
        ];
    }

    // Contact.
    if (preg_match('/\b(contact|support|help|phone|email|whatsapp)\b/', $lower)) {
        return [
            'answer' => 'Our team is happy to help. Send us a message from the contact page and we will get back to you.',
            'products' => [],
            'links' => [['label' => 'Contact ZUFÉ', 'url' => 'contact.php']],
            'suggestions' => ['Show me all products', 'What is your return policy?'],
        ];
    }

    // Categories (live).
    if (preg_match('/\b(categor|collection)/', $lower)) {
        $cats = [];
        $res = mysqli_query($con, 'SELECT id, cat_name FROM categories ORDER BY id ASC');
        if ($res) {
            while ($row = mysqli_fetch_assoc($res)) {
                $cats[] = ['label' => $row['cat_name'], 'url' => 'product.php?id=' . (int) $row['id']];
            }
        }
        if ($cats) {
            return [
                'answer' => 'ZUFÉ currently has these collections: '
                    . implode(', ', array_column($cats, 'label')) . '. Tap one to browse it.',
                'products' => [],
                'links' => $cats,
                'suggestions' => ['Show me all products', 'What are the delivery charges?'],
            ];
        }
    }

    // Cheapest / most expensive (live prices).
    if (preg_match('/\b(cheapest|lowest|budget|most expensive|highest)\b/', $lower)) {
        $products = zufe_all_products($con);
        if ($products) {
            usort($products, function ($a, $b) {
                return ((float) $a['price']) <=> ((float) $b['price']);
            });
            $pick = preg_match('/\b(most expensive|highest)\b/', $lower) ? end($products) : $products[0];
            $card = zufe_product_card($pick);
            return [
                'answer' => 'Right now that is ' . $pick['name'] . ' at ' . $card['price']
                    . ($card['in_stock'] ? ', and it is in stock.' : ', but it is currently out of stock.'),
                'products' => [$card],
                'links' => [],
                'suggestions' => ['Show me all products', 'What are the delivery charges?'],
            ];
        }
    }

    // All products / catalogue.
    if (preg_match('/\b(all|every|list|catalog|browse|shop|products|collection)\b/', $lower)
        && !preg_match('/\b(price|cost|how much)\b/', $lower)) {
        $products = zufe_all_products($con);
        if ($products) {
            return [
                'answer' => 'Here is what ZUFÉ has in the store right now, with live prices:',
                'products' => array_map('zufe_product_card', $products),
                'links' => [['label' => 'Open the shop', 'url' => 'product.php']],
                'suggestions' => ['What are the delivery charges?', 'What is your return policy?'],
            ];
        }
    }

    // Product search / price / size / colour (live).
    $found = zufe_find_products($con, $text);
    if ($found) {
        $cards = array_map('zufe_product_card', $found);
        if (count($found) === 1) {
            $p = $found[0];
            $answer = $p['name'] . ' is ' . $cards[0]['price'] . '. ' . trim((string) $p['description']);
            if ($cards[0]['sizes'] !== '') {
                $answer .= ' Sizes: ' . $cards[0]['sizes'] . '.';
            }
            if ($cards[0]['colors'] !== '') {
                $answer .= ' Colours: ' . $cards[0]['colors'] . '.';
            }
            $answer .= $cards[0]['in_stock'] ? ' It is in stock.' : ' It is currently out of stock.';
        } else {
            $answer = 'I found these matches in the store, with live prices:';
        }
        return [
            'answer' => $answer,
            'products' => $cards,
            'links' => [],
            'suggestions' => ['What are the delivery charges?', 'Show me all products', 'What is your return policy?'],
        ];
    }

    // Greeting.
    if (preg_match('/^(hi|hello|hey|salam|assalam|aoa)\b/', $lower)) {
        return [
            'answer' => 'Hello, and welcome to ZUFÉ. I can check live product prices, delivery charges, and our return policy. What are you looking for?',
            'products' => [],
            'links' => [],
            'suggestions' => ['Show me all products', 'What are the delivery charges?', 'What is your return policy?'],
        ];
    }

    // Honest fallback: never invent store facts.
    return [
        'answer' => 'I do not have that information in the store data, so I do not want to guess. '
            . 'I can help with product prices and availability, delivery charges, returns, and order tracking — '
            . 'or our team can answer from the contact page.',
        'products' => [],
        'links' => [
            ['label' => 'Contact support', 'url' => 'contact.php'],
            ['label' => 'FAQs', 'url' => 'faqs.php'],
        ],
        'suggestions' => ['Show me all products', 'What are the delivery charges?', 'What is your return policy?'],
    ];
}
