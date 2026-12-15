/* ZUFÉ shopping assistant widget.
   Talks to chatbot.php, which answers from live store data. */
(function () {
    if (document.getElementById('zufe-assistant-btn')) return;

    var btn = document.createElement('button');
    btn.id = 'zufe-assistant-btn';
    btn.className = 'zufe-assistant-btn';
    btn.type = 'button';
    btn.setAttribute('aria-label', 'Open the ZUFÉ shopping assistant');
    btn.innerHTML = '<span class="zufe-dot" aria-hidden="true"></span> Ask ZUFÉ';

    var panel = document.createElement('section');
    panel.className = 'zufe-assistant-panel';
    panel.id = 'zufe-assistant-panel';
    panel.setAttribute('aria-label', 'ZUFÉ shopping assistant');
    panel.innerHTML =
        '<div class="zufe-assistant-head">' +
        '  <div><h3>ZUFÉ Assistant</h3><p>Live prices, delivery &amp; returns</p></div>' +
        '  <button class="zufe-assistant-close" type="button" aria-label="Close assistant">&times;</button>' +
        '</div>' +
        '<div class="zufe-assistant-body" id="zufe-assistant-body"></div>' +
        '<form class="zufe-assistant-form" id="zufe-assistant-form">' +
        '  <input id="zufe-assistant-input" type="text" autocomplete="off" ' +
        '         placeholder="Ask about a product, price or delivery..." aria-label="Your question">' +
        '  <button type="submit">Send</button>' +
        '</form>';

    document.body.appendChild(btn);
    document.body.appendChild(panel);

    var body = panel.querySelector('#zufe-assistant-body');
    var form = panel.querySelector('#zufe-assistant-form');
    var input = panel.querySelector('#zufe-assistant-input');
    var greeted = false;

    function scrollDown() { body.scrollTop = body.scrollHeight; }

    function addMessage(text, who) {
        var el = document.createElement('div');
        el.className = 'zufe-msg ' + who;
        el.textContent = text;
        body.appendChild(el);
        scrollDown();
        return el;
    }

    function addCards(products) {
        if (!products || !products.length) return;
        var wrap = document.createElement('div');
        wrap.className = 'zufe-cards';
        products.forEach(function (p) {
            var a = document.createElement('a');
            a.className = 'zufe-card';
            a.href = p.url;
            var meta = [p.sizes ? 'Sizes ' + p.sizes : '', p.in_stock ? 'In stock' : 'Out of stock']
                .filter(Boolean).join(' · ');
            a.innerHTML =
                (p.image ? '<img src="" alt="">' : '') +
                '<span><span class="zufe-card-name"></span><br>' +
                '<span class="zufe-card-meta"></span></span>' +
                '<span class="zufe-card-price"></span>';
            if (p.image) { a.querySelector('img').src = p.image; a.querySelector('img').alt = p.name; }
            a.querySelector('.zufe-card-name').textContent = p.name;
            a.querySelector('.zufe-card-meta').textContent = meta;
            a.querySelector('.zufe-card-price').textContent = p.price;
            wrap.appendChild(a);
        });
        body.appendChild(wrap);
        scrollDown();
    }

    function addLinks(links) {
        if (!links || !links.length) return;
        var wrap = document.createElement('div');
        wrap.className = 'zufe-links';
        links.forEach(function (l) {
            var a = document.createElement('a');
            a.href = l.url;
            a.textContent = l.label;
            wrap.appendChild(a);
        });
        body.appendChild(wrap);
        scrollDown();
    }

    function addChips(suggestions) {
        if (!suggestions || !suggestions.length) return;
        var wrap = document.createElement('div');
        wrap.className = 'zufe-chips';
        suggestions.forEach(function (s) {
            var b = document.createElement('button');
            b.type = 'button';
            b.textContent = s;
            b.addEventListener('click', function () { ask(s); });
            wrap.appendChild(b);
        });
        body.appendChild(wrap);
        scrollDown();
    }

    function render(reply) {
        addMessage(reply.answer, 'bot');
        addCards(reply.products);
        addLinks(reply.links);
        addChips(reply.suggestions);
    }

    function ask(text) {
        var message = (text || '').trim();
        if (!message) return;
        addMessage(message, 'user');
        input.value = '';
        var typing = addMessage('Checking the store...', 'bot typing');
        fetch('chatbot.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ message: message })
        }).then(function (r) { return r.json(); })
          .then(function (reply) { typing.remove(); render(reply); })
          .catch(function () {
              typing.remove();
              addMessage('Sorry, I could not reach the store just now. Please try again, or use the contact page.', 'bot');
          });
    }

    function toggle(open) {
        panel.classList.toggle('open', open);
        if (open) {
            if (!greeted) {
                greeted = true;
                render({
                    answer: 'Hello, and welcome to ZUFÉ. Ask me about any product and I will check its live price, '
                        + 'or ask about delivery charges and returns.',
                    products: [],
                    links: [],
                    suggestions: ['Show me all products', 'What are the delivery charges?', 'What is your return policy?']
                });
            }
            input.focus();
        }
    }

    btn.addEventListener('click', function () {
        toggle(!panel.classList.contains('open'));
    });
    panel.querySelector('.zufe-assistant-close').addEventListener('click', function () { toggle(false); });
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') toggle(false);
    });
    form.addEventListener('submit', function (e) {
        e.preventDefault();
        ask(input.value);
    });
})();
