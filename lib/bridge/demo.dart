const String bridgeDemoHtml = '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <style>
    body {
      margin: 0;
      font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", sans-serif;
      background: #0f1420;
      color: #e8edf7;
      padding: 12px;
    }
    .panel {
      border-radius: 14px;
      background: linear-gradient(145deg, #141c2b, #111824);
      padding: 12px;
      margin-bottom: 10px;
      border: 1px solid #1f2a3d;
    }
    .symbol {
      font-size: 22px;
      font-weight: 700;
      margin-bottom: 6px;
    }
    .price {
      color: #31cf80;
      font-weight: 600;
      margin-bottom: 12px;
    }
    .kline {
      width: 100%;
      height: 180px;
      border-radius: 10px;
      background:
        linear-gradient(180deg, rgba(44, 124, 246, 0.28), rgba(44, 124, 246, 0.02)),
        repeating-linear-gradient(90deg, #152036 0, #152036 1px, transparent 1px, transparent 28px),
        repeating-linear-gradient(0deg, #152036 0, #152036 1px, transparent 1px, transparent 28px);
      display: flex;
      align-items: end;
      gap: 4px;
      padding: 0 10px 12px;
      box-sizing: border-box;
    }
    .bar {
      width: 8px;
      border-radius: 3px;
      background: #31cf80;
    }
    .bar.red {
      background: #ff5d5d;
    }
    .buttons { display: flex; gap: 8px; margin-top: 12px; }
    button {
      border: none;
      border-radius: 8px;
      padding: 8px 12px;
      color: #e8edf7;
      background: #22324f;
      font-weight: 600;
    }
    button.primary { background: #2c7cf6; }
    #toast {
      margin-top: 10px;
      color: #93a6c7;
      font-size: 12px;
    }
  </style>
</head>
<body>
  <div class="panel">
    <div class="symbol" id="symbol">BTCUSDT</div>
    <div class="price">68,421.52 (+2.13%)</div>
    <div class="kline" id="kline"></div>
    <div class="buttons">
      <button class="primary" onclick="sendToFlutter('buy_click', {symbol: state.symbol, side: 'buy'})">Buy</button>
      <button onclick="sendToFlutter('sell_click', {symbol: state.symbol, side: 'sell'})">Sell</button>
      <button onclick="sendToFlutter('refresh', {ts: Date.now()})">Refresh</button>
    </div>
    <div id="toast">Bridge ready</div>
  </div>

  <script>
    const state = { symbol: 'BTCUSDT' };

    function renderBars() {
      const kline = document.getElementById('kline');
      kline.innerHTML = '';
      for (let i = 0; i < 24; i++) {
        const bar = document.createElement('div');
        bar.className = Math.random() > 0.45 ? 'bar' : 'bar red';
        bar.style.height = (24 + Math.random() * 120) + 'px';
        kline.appendChild(bar);
      }
    }

    function sendToFlutter(type, payload) {
      if (window.Bridge && window.Bridge.postMessage) {
        window.Bridge.postMessage(JSON.stringify({ type, payload }));
      }
    }

    window.appBridge = {
      setSymbol(symbol) {
        state.symbol = symbol;
        document.getElementById('symbol').innerText = symbol;
        sendToFlutter('symbol_changed', { symbol });
      },
      showToast(message) {
        document.getElementById('toast').innerText = message;
      }
    };

    renderBars();
    sendToFlutter('ready', { symbol: state.symbol });
  </script>
</body>
</html>
''';
