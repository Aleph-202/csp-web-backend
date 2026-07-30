

const net = require('net');
const dgram = require('dgram');
const fs = require('fs');
const path = require('path');
const http = require('http');

const TCP_PORT = 5203;
const UDP_RELAY_PORT = 20202;
const LOG_FILE = path.join(__dirname, 'logs', 'chatTcpServer.txt');

const PHP_HOST = '127.0.0.1';
const PHP_PORT = 1080;


function log(message) {
    const timestamp = new Date().toISOString().replace('T', ' ').substring(0, 19);
    const line = `[${timestamp}] ${message}`;
    console.log(line);
    try {
        const dir = path.dirname(LOG_FILE);
        if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
        fs.appendFileSync(LOG_FILE, line + '\n');
    } catch (e) {}
}


const PacketType = {
    Name: 0,
    JoinChannel: 1,
    Welcome: 2,
    Message: 3,
    UserList: 4,
    LeaveChannel: 5,
    UserJoinedChannel: 6,
    UserLeftChannel: 7,
    Info: 8,
    GetUserInfo: 9,
    Error: 10,
    Suspend: 11,
    Ping: 12,
    Pong: 13,
    AddFriend: 14,
    Return: 15,
    Ban: 16
};

const PacketTypeNames = {};
for (const [k, v] of Object.entries(PacketType)) {
    PacketTypeNames[v] = k;
}


const Member = {
    Guest: 0,
    User: 1,
    Tester: 2,
    Mod: 3,
    SuperMod: 4
};


const channels = new Map(); // channelName -> Set<Client>
const defaultChannels = ['#global'];

defaultChannels.forEach(name => {
    channels.set(name, new Set());
});


function write7BitEncodedInt(value) {
    const bytes = [];
    let v = value >>> 0; // unsigned
    while (v >= 0x80) {
        bytes.push((v & 0x7F) | 0x80);
        v >>>= 7;
    }
    bytes.push(v & 0x7F);
    return Buffer.from(bytes);
}

function read7BitEncodedInt(buf, offset) {
    let result = 0;
    let shift = 0;
    let pos = offset;
    while (true) {
        const b = buf[pos++];
        result |= (b & 0x7F) << shift;
        shift += 7;
        if (!(b & 0x80)) break;
    }
    return { value: result >>> 0, nextPos: pos };
}

function writeString(str) {
    const strBytes = Buffer.from(str, 'utf8');
    const lenPrefix = write7BitEncodedInt(strBytes.length);
    return Buffer.concat([lenPrefix, strBytes]);
}

function readString(buf, offset) {
    const { value: len, nextPos } = read7BitEncodedInt(buf, offset);
    const str = buf.toString('utf8', nextPos, nextPos + len);
    return { value: str, nextPos: nextPos + len };
}

function buildPacketBody(type, writeFn) {
    const typeBuf = writeString(PacketTypeNames[type]);
    const restBuf = writeFn();
    return Buffer.concat([typeBuf, restBuf]);
}

function buildPacket(type, writeFn) {
    const body = buildPacketBody(type, writeFn);
    const header = Buffer.alloc(5);
    header[0] = 0x0A;
    header.writeInt32LE(body.length, 1);
    return Buffer.concat([header, body]);
}


const RELAY_PORT = 20202;


const gameServers = [
    // { host: '127.0.0.1', port: 20203 },
];


const relaySocket = dgram.createSocket('udp4');

relaySocket.on('listening', () => {
    const addr = relaySocket.address();
    log(`UDP Relay listening on ${addr.address}:${addr.port}`);
    log(``);
});

relaySocket.on('message', (msg, rinfo) => {
    const message = msg.toString('utf8');
    log(`UDP RECV from ${rinfo.address}:${rinfo.port} | ${message}`);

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
        relaySocket.send(msg, 0, msg.length, target.port, target.host, (err) => {
            if (err) {
                log(`  -> RELAY ERROR to ${target.host}:${target.port}: ${err.message}`);
            } else {
                log(`  -> RELAY OK to ${target.host}:${target.port}`);
            }
        });
    });
});

relaySocket.on('error', (err) => {
    log(`UDP Relay error: ${err.stack}`);
});

relaySocket.bind(RELAY_PORT);


function relayToUdp(message) {
    relaySocket.send(message, RELAY_PORT, '127.0.0.1', (err) => {
        if (err) log(`UDP send error: ${err.message}`);
    });
}


const clients = new Map(); // socket -> Client

class Client {
    constructor(socket) {
        this.socket = socket;
        this.nick = null;
        this.member = Member.Guest;
        this.rank = 0;
        this.version = '';
        this.deviceId = '';
        this.recvBuffer = Buffer.alloc(0);
        this.state = 0; // 0: waiting for marker, 1: waiting for length, 2: waiting for body
        this.bodyLength = 0;
        this.channels = new Set();
        this.suspended = false;
    }

    readPacket(data) {
        this.recvBuffer = Buffer.concat([this.recvBuffer, data]);

        while (true) {
            if (this.state === 0) {
                if (this.recvBuffer.length < 1) return;
                if (this.recvBuffer[0] !== 0x0A) {
                    log(`Invalid marker from ${this.nick || this.socket.remoteAddress}: expected 0x0A, got ${this.recvBuffer[0]}`);
                    this.socket.destroy();
                    return;
                }
                this.recvBuffer = this.recvBuffer.slice(1);
                this.state = 1;
            }

            if (this.state === 1) {
                if (this.recvBuffer.length < 4) return;
                this.bodyLength = this.recvBuffer.readInt32LE(0);
                this.recvBuffer = this.recvBuffer.slice(4);
                this.state = 2;
            }

            if (this.state === 2) {
                if (this.recvBuffer.length < this.bodyLength) return;
                const body = this.recvBuffer.slice(0, this.bodyLength);
                this.recvBuffer = this.recvBuffer.slice(this.bodyLength);
                this.state = 0;
                this.processBody(body);
            }
        }
    }

    processBody(body) {
        try {
            const { value: typeStr, nextPos: pos1 } = readString(body, 0);
            const typeId = PacketType[typeStr];
            if (typeId === undefined) {
                log(`Unknown packet type: ${typeStr} from ${this.nick || 'unknown'}`);
                return;
            }

            let offset = pos1;
            log(`RECV from ${this.nick || this.socket.remoteAddress}: ${typeStr}`);

            switch (typeId) {
                case PacketType.Name: {
                    const { value: nick } = readString(body, offset);
                    this.nick = nick;
                    log(`  -> Player set name: ${nick}`);
                    
                    const welcomePkt = buildPacket(PacketType.Welcome, () => {
                        return writeString('Welcome to CSP Chat!');
                    });
                    this.sendRaw(welcomePkt);
                    
                    this.sendPacket(PacketType.Pong, () => Buffer.alloc(4)); // pong with 0
                    break;
                }

                case PacketType.JoinChannel: {
                    const { value: channelName } = readString(body, offset);
                    log(`  -> ${this.nick} joins channel: ${channelName}`);
                    if (!channels.has(channelName)) {
                        channels.set(channelName, new Set());
                    }
                    channels.get(channelName).add(this);
                    this.channels.add(channelName);

                    
                    this.sendUserList(channelName);

                    
                    this.broadcastToChannel(channelName, PacketType.UserJoinedChannel, () => {
                        return this.writeUserView();
                    }, this);

                    
                    sendHistory(this, channelName);
                    break;
                }

                case PacketType.Message: {
                    const { value: channelName, nextPos: afterChan } = readString(body, offset);
                    const { value: text } = readString(body, afterChan);
                    log(`  -> ${this.nick} @ ${channelName}: ${text}`);

                    
                    if (this.suspended) {
                        this.sendPacket(PacketType.Error, () => writeString('You are banned from chat'));
                        return;
                    }

                    
                    this.broadcastToChannel(channelName, PacketType.Message, () => {
                        return Buffer.concat([
                            writeString(channelName),
                            writeString(this.nick),
                            writeString(text)
                        ]);
                    });

                    
                    saveMessage(this.nick, this.socket.remoteAddress, channelName, text, this.version);

                    
                    const udpMsg = `CHAT|${channelName}|${this.nick}|${text.replace(/\|/g, '&#124;').replace(/[\r\n]/g, '')}`;
                    relayToUdp(udpMsg);
                    break;
                }

                case PacketType.LeaveChannel: {
                    const { value: channelName } = readString(body, offset);
                    log(`  -> ${this.nick} leaves channel: ${channelName}`);
                    if (channels.has(channelName)) {
                        channels.get(channelName).delete(this);
                    }
                    this.channels.delete(channelName);

                    this.broadcastToChannel(channelName, PacketType.UserLeftChannel, () => {
                        return Buffer.concat([
                            writeString(channelName),
                            writeString(this.nick)
                        ]);
                    });
                    break;
                }

                case PacketType.Info: {
                    
                    const count = body.readInt32LE(offset);
                    offset += 4;
                    if (count > 0) {
                        const { value: nick } = readString(body, offset);
                        offset = nick ? readString(body, offset).nextPos : offset;
                        this.nick = nick || this.nick;
                    }
                    if (count > 1) {
                        this.member = body[offset++];
                    }
                    if (count > 2) {
                        this.rank = body[offset++];
                    }
                    if (count > 3) {
                        const { value: ver } = readString(body, offset);
                        this.version = ver;
                        offset = readString(body, offset).nextPos;
                    }
                    if (count > 4) {
                        const { value: devId } = readString(body, offset);
                        this.deviceId = devId;
                    }
                    log(`  -> Info: nick=${this.nick}, member=${this.member}, rank=${this.rank}, ver=${this.version}`);
                    break;
                }

                case PacketType.Ping: {
                    const pingValue = body.readInt32LE(offset);
                    
                    const pongBuf = Buffer.alloc(4);
                    pongBuf.writeInt32LE(pingValue, 0);
                    this.sendPacket(PacketType.Pong, () => pongBuf);
                    break;
                }

                case PacketType.Pong: {
                    
                    const pongValue = body.readInt32LE(offset);
                    log(`  -> Pong: ${pongValue}`);
                    break;
                }

                case PacketType.Suspend: {
                    const suspended = body[offset] !== 0;
                    this.suspended = suspended;
                    log(`  -> ${this.nick} suspend: ${suspended}`);
                    break;
                }

                default:
                    log(`  -> Unhandled packet type: ${typeStr} (${typeId})`);
                    break;
            }
        } catch (e) {
            log(`Error processing packet from ${this.nick || this.socket.remoteAddress}: ${e.message}`);
        }
    }

    writeUserView() {
        // UserView.WriteTo: count(5), nick, member(byte), rank(byte), version, deviceId
        return Buffer.concat([
            Buffer.from([5, 0, 0, 0]), // count = 5 (int32 LE)
            writeString(this.nick || 'Unknown'),
            Buffer.from([this.member]),
            Buffer.from([this.rank]),
            writeString(this.version || '0'),
            writeString(this.deviceId || '')
        ]);
    }

    sendUserList(channelName) {
        const users = channels.get(channelName);
        if (!users) return;

        const userViews = [];
        users.forEach(client => {
            if (client.nick) {
                userViews.push(client.writeUserView());
            }
        });

        const packet = buildPacket(PacketType.UserList, () => {
            const countBuf = Buffer.alloc(4);
            countBuf.writeInt32LE(userViews.length, 0);
            return Buffer.concat([writeString(channelName), countBuf, ...userViews]);
        });

        this.sendRaw(packet);
    }

    broadcastToChannel(channelName, packetType, bodyFn, excludeClient = null) {
        const users = channels.get(channelName);
        if (!users) return;

        const packet = buildPacket(packetType, bodyFn);

        users.forEach(client => {
            if (client !== excludeClient && client.nick) {
                client.sendRaw(packet);
            }
        });

        
        if (excludeClient && packetType === PacketType.Message) {
            
        }
    }

    sendPacket(type, bodyFn) {
        const packet = buildPacket(type, bodyFn);
        this.sendRaw(packet);
    }

    sendRaw(data) {
        if (this.socket && !this.socket.destroyed) {
            try {
                this.socket.write(data);
            } catch (e) {
                log(`Error sending to ${this.nick}: ${e.message}`);
            }
        }
    }
}


function phpGet(path, callback) {
    const options = {
        hostname: PHP_HOST,
        port: PHP_PORT,
        path: path,
        method: 'GET'
    };
    const req = http.request(options, (res) => {
        let data = '';
        res.on('data', (chunk) => { data += chunk; });
        res.on('end', () => { callback(null, data.trim()); });
    });
    req.on('error', (e) => { callback(e, null); });
    req.setTimeout(5000, () => { req.destroy(); callback(new Error('timeout'), null); });
    req.end();
}

function saveMessage(nick, ip, channelName, text, version) {
    const params = new URLSearchParams({
        name: nick,
        msg: text,
        version: version,
        source: channelName,
        ip: ip
    });
    const path = `/server/chatSend.php?${params.toString()}`;

    phpGet(path, (err, result) => {
        if (err) {
            log(`chatSend error: ${err.message}`);
        } else {
            log(`  -> Saved via PHP: msgID=${result}`);
        }
    });
}

function loadHistory(channelName, limit, callback) {
    const params = new URLSearchParams({
        source: channelName,
        limit: String(limit)
    });
    const path = `/server/chatGet.php?${params.toString()}`;

    phpGet(path, (err, result) => {
        if (err) {
            log(`chatGet error: ${err.message}`);
            callback([]);
            return;
        }
        if (!result) {
            callback([]);
            return;
        }
        const lines = result.split('\n').filter(l => l.trim());
        const messages = lines.map(line => {
            const parts = line.split('|');
            return {
                msgID: parts[0] || '',
                name: parts[1] || '',
                msg: parts[2] || '',
                version: parts[3] || '',
                updateTime: parts[4] || '',
                source: parts[5] || ''
            };
        });
        callback(messages);
    });
}

function sendHistory(client, channelName) {
    loadHistory(channelName, 50, (messages) => {
        if (messages.length === 0) return;

        log(`  -> Sending ${messages.length} history messages to ${client.nick}`);

        for (const m of messages) {
            const packet = buildPacket(PacketType.Message, () => {
                return Buffer.concat([
                    writeString(channelName),
                    writeString(m.name),
                    writeString(m.msg)
                ]);
            });
            client.sendRaw(packet);
        }
    });
}


const server = net.createServer((socket) => {
    const client = new Client(socket);
    const addr = socket.remoteAddress;
    log(`New connection from ${addr}:${socket.remotePort}`);

    clients.set(socket, client);

    socket.on('data', (data) => {
        client.readPacket(data);
    });

    socket.on('close', () => {
        log(`Disconnected: ${client.nick || addr}`);
        
        client.channels.forEach(channelName => {
            if (channels.has(channelName)) {
                channels.get(channelName).delete(client);
                
                client.broadcastToChannel(channelName, PacketType.UserLeftChannel, () => {
                    return Buffer.concat([
                        writeString(channelName),
                        writeString(client.nick || 'Unknown')
                    ]);
                });
            }
        });
        clients.delete(socket);
    });

    socket.on('error', (err) => {
        log(`Socket error from ${client.nick || addr}: ${err.message}`);
    });

    
    socket.setNoDelay(true);
});

server.on('error', (err) => {
    log(`TCP Server error: ${err.message}`);
    process.exit(1);
});

server.listen(TCP_PORT, '0.0.0.0', () => {
    log(`========================================`);
    log(`TCP Server started on port ${TCP_PORT}`);
    log(``);
    log(`UDP relay target: 127.0.0.1:${UDP_RELAY_PORT}`);
    log(`========================================`);

});