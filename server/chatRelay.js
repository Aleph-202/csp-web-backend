

const dgram = require('dgram');
const fs = require('fs');
const path = require('path');

const RELAY_PORT = 20202;
const LOG_FILE = path.join(__dirname, 'logs', 'chatRelay.txt');


const gameServers = [

    // { host: '127.0.0.1', port: 20203 },
];


function log(message) {
    const timestamp = new Date().toISOString().replace('T', ' ').substring(0, 19);
    const line = `[${timestamp}] ${message}`;
    console.log(line);

    try {
        const dir = path.dirname(LOG_FILE);
        if (!fs.existsSync(dir)) {
            fs.mkdirSync(dir, { recursive: true });
        }
        fs.appendFileSync(LOG_FILE, line + '\n');
    } catch (e) {
        
    }
}


const server = dgram.createSocket('udp4');

server.on('listening', () => {
    const address = server.address();
    log(`Chat Relay Server listening on ${address.address}:${address.port}`);
    log(`Game servers registered: ${gameServers.length > 0 ? gameServers.map(s => `${s.host}:${s.port}`).join(', ') : 'none (relay-only mode)'}`);
    log('Ready to receive chat messages from PHP backend.');
});

server.on('message', (msg, rinfo) => {
    const message = msg.toString('utf8');
    log(`RECV from ${rinfo.address}:${rinfo.port} | ${message}`);

    
    const parts = message.split('|');
    const type = parts.length > 0 ? parts[0] : '';

    if (type === 'BAN' || type === 'UNBAN') {
        log(`  -> MODERATION: ${type} player=${parts[1] || '?'}`);
    } else if (type === 'PING') {
        
        log('  -> PING received');
    } else {
        
        log(`  -> CHAT: [${parts[0] || '?'}] ${parts[1] || '?'}: ${parts[2] || ''}`);
    }

    
    gameServers.forEach((target) => {
        server.send(msg, 0, msg.length, target.port, target.host, (err) => {
            if (err) {
                log(`  -> RELAY ERROR to ${target.host}:${target.port}: ${err.message}`);
            } else {
                log(`  -> RELAY OK to ${target.host}:${target.port}`);
            }
        });
    });
});

server.on('error', (err) => {
    log(`Server error: ${err.stack}`);
    server.close();
});

server.bind(RELAY_PORT);

log('Starting Critical Strike Portable Chat Relay...');