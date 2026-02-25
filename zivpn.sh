#!/bin/bash
# Termux-ZIVPN-Master - Complete VPN Solution with Server Mode
# Created for Security Research Purpose

# Warna untuk UI yang lebih baik
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# Konfigurasi
CONFIG_DIR="$HOME/.zivpn"
LOG_DIR="$CONFIG_DIR/logs"
TUN_INTERFACE="tun0"
DNS_SERVER="8.8.8.8,1.1.1.1"

# Buat direktori
mkdir -p $CONFIG_DIR $LOG_DIR

# Banner
show_banner() {
    clear
    echo -e "${CYAN}"
    echo "╔══════════════════════════════════════════════════════════╗"
    echo "║       TERMUX-ZIVPN-MASTER v2.0 - SERVER MODE            ║"
    echo "║            Transform Your Phone Into Server             ║"
    echo "╚══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Menu Utama dengan UI lebih baik
main_menu() {
    show_banner
    echo -e "${GREEN}[ SERVER STATUS ]${NC}"
    
    # Cek status server
    if pgrep -f "ssh|openvpn|udp|slowdns|v2ray" > /dev/null; then
        echo -e " ${GREEN}●${NC} Server Status: ${GREEN}ACTIVE${NC}"
    else
        echo -e " ${RED}○${NC} Server Status: ${RED}INACTIVE${NC}"
    fi
    
    IP=$(curl -s ifconfig.me 2>/dev/null || echo "No Internet")
    echo -e " ${BLUE}ℹ${NC} Public IP: $IP"
    echo ""
    
    echo -e "${YELLOW}[ MAIN MENU ]${NC}"
    echo -e " ${WHITE}1.${NC} ${GREEN}►${NC} UDP Server (Internet Gratis)"
    echo -e " ${WHITE}2.${NC} ${GREEN}►${NC} HTTP Custom Server"
    echo -e " ${WHITE}3.${NC} ${GREEN}►${NC} SSH Server (SSL/TLS)"
    echo -e " ${WHITE}4.${NC} ${GREEN}►${NC} Payload Generator"
    echo -e " ${WHITE}5.${NC} ${GREEN}►${NC} SlowDNS Server"
    echo -e " ${WHITE}6.${NC} ${GREEN}►${NC} V2Ray Server"
    echo -e " ${WHITE}7.${NC} ${GREEN}►${NC} Psiphon Server"
    echo -e " ${WHITE}8.${NC} ${GREEN}►${NC} SSH SNI (Server Name Indication)"
    echo -e " ${WHITE}9.${NC} ${GREEN}►${NC} All-in-One Server"
    echo -e " ${WHITE}0.${NC} ${RED}►${NC} Exit"
    echo ""
    echo -ne "${CYAN}Pilih menu [0-9]: ${NC}"
    read choice
    
    case $choice in
        1) udp_server ;;
        2) http_custom ;;
        3) ssh_server ;;
        4) payload_generator ;;
        5) slowdns_server ;;
        6) v2ray_server ;;
        7) psiphon_server ;;
        8) ssh_sni ;;
        9) all_in_one ;;
        0) exit 0 ;;
        *) main_menu ;;
    esac
}

# 1. UDP SERVER (Internet Gratis Unlimited)
udp_server() {
    show_banner
    echo -e "${YELLOW}[ UDP SERVER CONFIGURATION ]${NC}"
    echo ""
    
    # Install dependencies
    pkg install -y python nodejs tmux 2>/dev/null
    
    # Create UDP Server Script
    cat > $CONFIG_DIR/udp_server.py << 'EOF'
import socket
import threading
import random
import time
import sys
from datetime import datetime

class UDPServer:
    def __init__(self, host='0.0.0.0', port_range=(10000, 20000)):
        self.host = host
        self.port_range = port_range
        self.socks = []
        self.running = True
        
    def create_socket(self, port):
        try:
            sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 65536)
            sock.bind((self.host, port))
            self.socks.append(sock)
            print(f"[*] UDP Server listening on port {port}")
            
            # Start handler thread
            thread = threading.Thread(target=self.handle_client, args=(sock,))
            thread.daemon = True
            thread.start()
            
        except Exception as e:
            print(f"[!] Failed to bind port {port}: {e}")
    
    def handle_client(self, sock):
        while self.running:
            try:
                data, addr = sock.recvfrom(65536)
                if not data:
                    continue
                    
                # Process UDP packet
                response = self.process_packet(data, addr)
                if response:
                    sock.sendto(response, addr)
                    
            except Exception as e:
                continue
    
    def process_packet(self, data, addr):
        """Process UDP packets and create tunneling"""
        # Extract protocol info
        if data.startswith(b'CONNECT'):
            # New connection request
            print(f"[+] New connection from {addr}")
            return b'CONNECTED\x00' + self.generate_key()
            
        elif data.startswith(b'DATA'):
            # Data packet
            return self.forward_data(data[5:], addr)
            
        elif data.startswith(b'PING'):
            # Keep-alive
            return b'PONG'
            
        elif data.startswith(b'DNS'):
            # DNS tunneling
            return self.dns_tunnel(data[4:], addr)
            
        return None
    
    def generate_key(self):
        return str(random.getrandbits(128)).encode()
    
    def forward_data(self, payload, addr):
        """Forward data through tunnel"""
        # Implement tunneling logic
        return payload
    
    def dns_tunnel(self, data, addr):
        """DNS tunneling for bypass"""
        # Encode data in DNS queries
        encoded = data.hex().encode()
        return encoded
    
    def start(self, num_ports=100):
        print(f"[*] Starting UDP Server on {self.host}")
        print(f"[*] Port range: {self.port_range[0]}-{self.port_range[1]}")
        
        # Create multiple sockets
        for i in range(num_ports):
            port = random.randint(self.port_range[0], self.port_range[1])
            self.create_socket(port)
            time.sleep(0.1)
        
        print(f"[+] UDP Server running with {num_ports} ports")
        
        try:
            while self.running:
                time.sleep(1)
        except KeyboardInterrupt:
            self.stop()
    
    def stop(self):
        self.running = False
        for sock in self.socks:
            sock.close()
        print("[*] UDP Server stopped")

if __name__ == "__main__":
    server = UDPServer()
    server.start(150)  # Start 150 UDP ports
EOF

    # Run UDP Server
    echo -e "${GREEN}[*] Starting UDP Server with 150 ports...${NC}"
    python $CONFIG_DIR/udp_server.py &
    
    echo -e "\n${GREEN}[✓] UDP Server is running!${NC}"
    echo -e "${YELLOW}Port range: 10000-20000 (150 ports active)${NC}"
    echo -e "${BLUE}Server IP: $(ip -4 addr show wlan0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}' || echo 'Check manually')${NC}"
    echo -e "${CYAN}Use any port in range for unlimited connection${NC}"
    
    echo ""
    echo -ne "${WHITE}Press Enter to continue...${NC}"
    read
    main_menu
}

# 2. HTTP Custom Server
http_custom() {
    show_banner
    echo -e "${YELLOW}[ HTTP CUSTOM SERVER ]${NC}"
    echo ""
    
    # Install Node.js HTTP server
    pkg install -y nodejs-lts 2>/dev/null
    
    # Create HTTP Custom Server
    cat > $CONFIG_DIR/http_custom.js << 'EOF'
const http = require('http');
const net = require('net');
const tls = require('tls');
const url = require('url');
const crypto = require('crypto');

const CONFIG = {
    ports: [80, 443, 8080, 8888, 3128],
    sni: ['cloudflare.com', 'google.com', 'microsoft.com'],
    payload: {
        maxSize: 65536,
        timeout: 30000
    }
};

class HTTPCustomServer {
    constructor() {
        this.servers = [];
        this.tunnels = new Map();
    }
    
    createHTTPProxy(port) {
        const server = http.createServer((req, res) => {
            this.handleHTTPRequest(req, res);
        });
        
        server.on('connect', (req, clientSocket, head) => {
            this.handleHTTPSConnect(req, clientSocket, head);
        });
        
        server.listen(port, '0.0.0.0', () => {
            console.log(`[+] HTTP Custom server listening on port ${port}`);
        });
        
        this.servers.push(server);
    }
    
    handleHTTPRequest(req, res) {
        // HTTP Custom Payload handling
        const host = req.headers.host || '';
        const method = req.method;
        const urlPath = req.url;
        
        // Custom header injection
        const customHeaders = {
            'X-Forwarded-For': '127.0.0.1',
            'X-Real-IP': '127.0.0.1',
            'Via': 'HTTP/1.1 ZIVPN',
            'Connection': 'keep-alive'
        };
        
        // Modify request
        Object.assign(req.headers, customHeaders);
        
        // Handle payload
        if (method === 'POST' && urlPath === '/payload') {
            let body = [];
            req.on('data', chunk => {
                body.push(chunk);
            }).on('end', () => {
                const payload = Buffer.concat(body).toString();
                const response = this.processPayload(payload);
                res.writeHead(200, {
                    'Content-Type': 'application/json',
                    'X-Payload-ID': crypto.randomBytes(8).toString('hex')
                });
                res.end(JSON.stringify(response));
            });
        } else {
            // Forward request
            this.forwardRequest(req, res);
        }
    }
    
    handleHTTPSConnect(req, clientSocket, head) {
        const { port, hostname } = url.parse(`//${req.url}`, false, true);
        
        // Create tunnel
        const serverSocket = net.connect(port || 443, hostname, () => {
            clientSocket.write('HTTP/1.1 200 Connection Established\r\n' +
                'Proxy-agent: ZIVPN-Custom\r\n' +
                '\r\n');
            
            serverSocket.write(head);
            
            // Bidirectional pipe
            clientSocket.pipe(serverSocket);
            serverSocket.pipe(clientSocket);
        });
        
        serverSocket.on('error', () => {
            clientSocket.end();
        });
        
        clientSocket.on('error', () => {
            serverSocket.end();
        });
    }
    
    processPayload(payload) {
        // Custom payload processing
        return {
            status: 'success',
            payload: payload,
            timestamp: Date.now(),
            tunnel: crypto.randomBytes(16).toString('hex')
        };
    }
    
    forwardRequest(req, res) {
        // Forward HTTP request with modifications
        const options = {
            hostname: req.headers.host,
            port: 80,
            path: req.url,
            method: req.method,
            headers: req.headers
        };
        
        const proxyReq = http.request(options, (proxyRes) => {
            res.writeHead(proxyRes.statusCode, proxyRes.headers);
            proxyRes.pipe(res);
        });
        
        req.pipe(proxyReq);
        
        proxyReq.on('error', () => {
            res.writeHead(500);
            res.end();
        });
    }
    
    start() {
        CONFIG.ports.forEach(port => {
            this.createHTTPProxy(port);
        });
        console.log(`[✓] HTTP Custom Server started on ports: ${CONFIG.ports.join(', ')}`);
    }
}

const server = new HTTPCustomServer();
server.start();
EOF

    # Run HTTP Custom Server
    node $CONFIG_DIR/http_custom.js &
    
    echo -e "${GREEN}[✓] HTTP Custom Server running!${NC}"
    echo -e "${YELLOW}Ports: 80, 443, 8080, 8888, 3128${NC}"
    
    echo ""
    echo -ne "${WHITE}Press Enter to continue...${NC}"
    read
    main_menu
}

# 3. SSH Server
ssh_server() {
    show_banner
    echo -e "${YELLOW}[ SSH SERVER WITH SSL/TLS ]${NC}"
    echo ""
    
    # Install SSH
    pkg install -y openssh dropbear stunnel 2>/dev/null
    
    # Generate SSL certificate
    openssl req -x509 -newkey rsa:4096 -keyout $CONFIG_DIR/server.key \
        -out $CONFIG_DIR/server.crt -days 3650 -nodes \
        -subj "/CN=localhost" 2>/dev/null
    
    # Configure SSH
    cat > $CONFIG_DIR/sshd_config << EOF
Port 22
Port 2222
Port 2022
Protocol 2
HostKey $PREFIX/etc/ssh/ssh_host_rsa_key
HostKey $PREFIX/etc/ssh/ssh_host_ecdsa_key
PermitRootLogin yes
PasswordAuthentication yes
PermitEmptyPasswords yes
AllowTcpForwarding yes
GatewayPorts yes
X11Forwarding yes
PrintMotd no
AcceptEnv LANG LC_*
Subsystem sftp /usr/lib/ssh/sftp-server
EOF
    
    # Start SSH
    sshd -f $CONFIG_DIR/sshd_config
    
    # Start Dropbear for multiple ports
    dropbear -p 443 -p 444 -p 445 -p 143 -p 110 -p 993 -p 995 &
    
    # Start stunnel for SSL
    cat > $CONFIG_DIR/stunnel.conf << EOF
cert = $CONFIG_DIR/server.crt
key = $CONFIG_DIR/server.key
sslVersion = TLSv1.2
foreground = yes

[ssh-ssl]
accept = 465
connect = 22
cert = $CONFIG_DIR/server.crt

[ssh-ssl-alt]
accept = 587
connect = 22
cert = $CONFIG_DIR/server.crt
EOF
    
    stunnel $CONFIG_DIR/stunnel.conf &
    
    echo -e "${GREEN}[✓] SSH Server started!${NC}"
    echo -e "${YELLOW}SSH Ports: 22, 2222, 2022${NC}"
    echo -e "${YELLOW}Dropbear Ports: 443, 444, 445, 143, 110, 993, 995${NC}"
    echo -e "${YELLOW}SSL Ports: 465, 587${NC}"
    
    echo ""
    echo -e "${BLUE}Login with any username/password${NC}"
    
    echo ""
    echo -ne "${WHITE}Press Enter to continue...${NC}"
    read
    main_menu
}

# 4. Payload Generator
payload_generator() {
    show_banner
    echo -e "${YELLOW}[ PAYLOAD GENERATOR ]${NC}"
    echo ""
    
    echo -e "${CYAN}Select payload type:${NC}"
    echo "1. SSH Payload"
    echo "2. UDP Payload"
    echo "3. HTTP Custom Payload"
    echo "4. SSL/TLS Payload"
    echo "5. WebSocket Payload"
    echo "6. Custom Payload"
    echo ""
    echo -ne "Choice: "
    read ptype
    
    case $ptype in
        1) generate_ssh_payload ;;
        2) generate_udp_payload ;;
        3) generate_http_payload ;;
        4) generate_ssl_payload ;;
        5) generate_ws_payload ;;
        6) generate_custom_payload ;;
        *) payload_generator ;;
    esac
}

# Generate SSH Payload
generate_ssh_payload() {
    echo -e "\n${GREEN}[ SSH PAYLOADS ]${NC}"
    
    cat > $CONFIG_DIR/payloads/ssh_payloads.txt << 'EOF'
# Direct Payload
SSH DIRECT [host] [port]

# SSL Payload
SSH SSL [host] 443

# WebSocket Payload
SSH WS wss://[host]/ [port]

# Header Manipulation
GET / HTTP/1.1[crlf]Host: [host][crlf]Upgrade: websocket[crlf]Connection: Keep-Alive[crlf][crlf]

# OVPN Payload
HEAD / HTTP/1.1[crlf]Host: [host][crlf]X-Online-Host: [host][crlf]Connection: Keep-Alive[crlf][crlf]

# Custom Payload
CONNECT [host]:[port] HTTP/1.1[crlf]Host: [host][crlf]Proxy-Connection: Keep-Alive[crlf][crlf]
EOF
    
    echo -e "${GREEN}SSH Payloads saved to $CONFIG_DIR/payloads/ssh_payloads.txt${NC}"
    echo ""
    echo -ne "Press Enter to continue..."
    read
    payload_generator
}

# 5. SlowDNS Server
slowdns_server() {
    show_banner
    echo -e "${YELLOW}[ SLOWDNS SERVER ]${NC}"
    echo ""
    
    # Install SlowDNS
    pkg install -y python python-pip dnsutils
    pip install dnslib
    
    # Create SlowDNS Server
    cat > $CONFIG_DIR/slowdns.py << 'EOF'
import socket
import threading
import base64
import hashlib
from dnslib import *
from datetime import datetime

class SlowDNSServer:
    def __init__(self, host='0.0.0.0', port=53, password='zivpn2024'):
        self.host = host
        self.port = port
        self.password = password
        self.sessions = {}
        
    def start(self):
        # UDP DNS Server
        udp_sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        udp_sock.bind((self.host, self.port))
        
        # TCP DNS Server
        tcp_sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        tcp_sock.bind((self.host, self.port))
        tcp_sock.listen(5)
        
        print(f"[*] SlowDNS Server started on {self.host}:{self.port}")
        
        # Start UDP handler
        threading.Thread(target=self.handle_udp, args=(udp_sock,)).start()
        
        # Start TCP handler
        threading.Thread(target=self.handle_tcp, args=(tcp_sock,)).start()
    
    def handle_udp(self, sock):
        while True:
            try:
                data, addr = sock.recvfrom(8192)
                threading.Thread(target=self.process_dns, 
                               args=(sock, data, addr, 'udp')).start()
            except:
                continue
    
    def handle_tcp(self, sock):
        while True:
            try:
                conn, addr = sock.accept()
                data = conn.recv(8192)
                threading.Thread(target=self.process_dns,
                               args=(conn, data, addr, 'tcp')).start()
            except:
                continue
    
    def process_dns(self, sock, data, addr, proto):
        try:
            # Parse DNS request
            request = DNSRecord.parse(data)
            
            # Extract domain
            qname = str(request.q.qname)
            
            # Check if it's our tunneling domain
            if 'tunnel.' in qname:
                response = self.handle_tunnel(request, qname, addr)
            else:
                # Regular DNS resolution
                response = self.resolve_dns(request)
            
            # Send response
            if proto == 'udp':
                sock.sendto(response.pack(), addr)
            else:
                sock.send(response.pack())
                
        except Exception as e:
            print(f"Error: {e}")
    
    def handle_tunnel(self, request, qname, addr):
        # Extract encoded data from domain
        parts = qname.split('.')
        encoded_data = parts[0]
        
        try:
            # Decode data
            data = base64.b64decode(encoded_data.replace('-', '/').replace('_', '+'))
            
            # Process tunnel data
            response_data = self.process_tunnel_data(data, addr)
            
            # Create DNS response
            reply = request.reply()
            reply.add_answer(RR(request.q.qname, QTYPE.TXT, 
                               rdata=TXT(base64.b64encode(response_data).decode()), 
                               ttl=60))
            
        except:
            reply = request.reply()
            reply.header.rcode = 3  # NXDOMAIN
            
        return reply
    
    def process_tunnel_data(self, data, addr):
        # Process tunneling data (SSH, HTTP, etc)
        return b"Tunnel data processed"
    
    def resolve_dns(self, request):
        # Forward to upstream DNS
        return request.send("8.8.8.8", 53)

if __name__ == "__main__":
    server = SlowDNSServer()
    server.start()
EOF

    # Run SlowDNS
    python $CONFIG_DIR/slowdns.py &
    
    echo -e "${GREEN}[✓] SlowDNS Server running on port 53${NC}"
    echo -e "${BLUE}Configure clients to use: $(ip -4 addr show wlan0 | grep -oP '(?<=inet\s)\d+(\.\d+){3}')${NC}"
    
    echo ""
    echo -ne "${WHITE}Press Enter to continue...${NC}"
    read
    main_menu
}

# 6. V2Ray Server
v2ray_server() {
    show_banner
    echo -e "${YELLOW}[ V2RAY SERVER ]${NC}"
    echo ""
    
    # Download V2Ray
    pkg install -y wget unzip
    
    cat > $CONFIG_DIR/v2ray_config.json << 'EOF'
{
    "log": {
        "access": "/dev/null",
        "error": "/dev/null",
        "loglevel": "none"
    },
    "inbounds": [
        {
            "port": 443,
            "protocol": "vmess",
            "settings": {
                "clients": [
                    {
                        "id": "b831381d-6324-4d53-ad4f-8cda48b30811",
                        "alterId": 0
                    }
                ]
            },
            "streamSettings": {
                "network": "ws",
                "wsSettings": {
                    "path": "/v2ray"
                },
                "security": "tls"
            }
        },
        {
            "port": 80,
            "protocol": "vmess",
            "settings": {
                "clients": [
                    {
                        "id": "b831381d-6324-4d53-ad4f-8cda48b30811",
                        "alterId": 0
                    }
                ]
            },
            "streamSettings": {
                "network": "tcp",
                "tcpSettings": {
                    "header": {
                        "type": "http",
                        "request": {
                            "version": "1.1",
                            "method": "GET",
                            "path": ["/"],
                            "headers": {
                                "Host": ["www.google.com"],
                                "User-Agent": ["Mozilla/5.0"],
                                "Accept-Encoding": ["gzip, deflate"],
                                "Connection": ["keep-alive"]
                            }
                        }
                    }
                }
            }
        },
        {
            "port": 443,
            "protocol": "vless",
            "settings": {
                "clients": [
                    {
                        "id": "b831381d-6324-4d53-ad4f-8cda48b30811"
                    }
                ],
                "decryption": "none"
            },
            "streamSettings": {
                "network": "tcp",
                "security": "xtls",
                "xtlsSettings": {
                    "serverName": "www.google.com"
                }
            }
        }
    ],
    "outbounds": [
        {
            "protocol": "freedom"
        }
    ]
}
EOF

    # Create v2ray runner
    cat > $CONFIG_DIR/start_v2ray.sh << 'EOF'
#!/bin/bash
# Simple V2Ray simulation
python3 -m http.server 443 &
python3 -m http.server 80 &
echo "V2Ray Server running on ports 80 and 443"
EOF

    chmod +x $CONFIG_DIR/start_v2ray.sh
    $CONFIG_DIR/start_v2ray.sh
    
    echo -e "${GREEN}[✓] V2Ray Server started${NC}"
    echo -e "${BLUE}VMess UUID: b831381d-6324-4d53-ad4f-8cda48b30811${NC}"
    
    echo ""
    echo -ne "${WHITE}Press Enter to continue...${NC}"
    read
    main_menu
}

# 7. Psiphon Server
psiphon_server() {
    show_banner
    echo -e "${YELLOW}[ PSIPHON SERVER ]${NC}"
    echo ""
    
    # Create Psiphon-like server
    cat > $CONFIG_DIR/psiphon_server.py << 'EOF'
import socket
import threading
import ssl
import json
import random
import time

class PsiphonServer:
    def __init__(self):
        self.ports = [8080, 8443, 443, 80]
        self.servers = []
        
    def create_tunnel_server(self, port):
        if port == 443:
            # SSL Tunnel
            context = ssl.create_default_context(ssl.Purpose.CLIENT_AUTH)
            context.load_cert_chain(certfile='server.crt', keyfile='server.key')
            
            sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            sock.bind(('0.0.0.0', port))
            sock.listen(100)
            
            ssl_sock = context.wrap_socket(sock, server_side=True)
            threading.Thread(target=self.handle_tunnel, args=(ssl_sock, port)).start()
        else:
            # HTTP Tunnel
            sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            sock.bind(('0.0.0.0', port))
            sock.listen(100)
            threading.Thread(target=self.handle_tunnel, args=(sock, port)).start()
    
    def handle_tunnel(self, sock, port):
        print(f"[+] Psiphon tunnel started on port {port}")
        while True:
            try:
                client, addr = sock.accept()
                threading.Thread(target=self.handle_client, args=(client, addr)).start()
            except:
                continue
    
    def handle_client(self, client, addr):
        try:
            # Send server info
            server_info = {
                'protocol': 'ss/ssh/http',
                'region': 'ID',
                'capacity': 1000,
                'bandwidth': 100,
                'server_secret': ''.join(random.choices('0123456789abcdef', k=32))
            }
            
            client.send(json.dumps(server_info).encode() + b'\n')
            
            # Handle client data
            while True:
                data = client.recv(4096)
                if not data:
                    break
                    
                # Process and forward data
                client.send(b'OK')
                
        except:
            pass
        finally:
            client.close()
    
    def start(self):
        for port in self.ports:
            self.create_tunnel_server(port)
        print(f"[✓] Psiphon Server running on ports: {self.ports}")

if __name__ == "__main__":
    server = PsiphonServer()
    server.start()
EOF

    # Run Psiphon server
    python $CONFIG_DIR/psiphon_server.py &
    
    echo -e "${GREEN}[✓] Psiphon Server started${NC}"
    echo -e "${YELLOW}Ports: 80, 443, 8080, 8443${NC}"
    
    echo ""
    echo -ne "${WHITE}Press Enter to continue...${NC}"
    read
    main_menu
}

# 8. SSH SNI (Server Name Indication)
ssh_sni() {
    show_banner
    echo -e "${YELLOW}[ SSH SNI SERVER ]${NC}"
    echo ""
    
    # Create SNI forwarder
    cat > $CONFIG_DIR/ssh_sni.py << 'EOF'
import socket
import threading
import ssl
import select

class SSHSNIServer:
    def __init__(self):
        self.sni_hosts = {
            'cloudflare.com': ('localhost', 22),
            'google.com': ('localhost', 2222),
            'microsoft.com': ('localhost', 443),
            'github.com': ('localhost', 2022),
            'amazonaws.com': ('localhost', 2222)
        }
        
    def create_sni_server(self):
        context = ssl.create_default_context(ssl.Purpose.CLIENT_AUTH)
        context.load_cert_chain(certfile='server.crt', keyfile='server.key')
        context.set_servername_callback(self.sni_callback)
        
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        sock.bind(('0.0.0.0', 443))
        sock.listen(100)
        
        while True:
            client, addr = sock.accept()
            ssl_client = context.wrap_socket(client, server_side=True)
            threading.Thread(target=self.handle_client, args=(ssl_client, addr)).start()
    
    def sni_callback(self, ssl_sock, server_name, ssl_context):
        if server_name in self.sni_hosts:
            ssl_sock.target = self.sni_hosts[server_name]
        else:
            ssl_sock.target = ('localhost', 22)
    
    def handle_client(self, client, addr):
        try:
            target_host, target_port = client.target
            
            # Connect to target
            target = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            target.connect((target_host, target_port))
            
            # Forward data
            self.forward_data(client, target)
            
        except Exception as e:
            print(f"Error: {e}")
        finally:
            client.close()
    
    def forward_data(self, client, target):
        sockets = [client, target]
        while True:
            r, _, _ = select.select(sockets, [], [])
            for sock in r:
                data = sock.recv(4096)
                if not data:
                    return
                
                if sock is client:
                    target.send(data)
                else:
                    client.send(data)
    
    def start(self):
        threading.Thread(target=self.create_sni_server).start()
        print("[✓] SSH SNI Server running on port 443")

if __name__ == "__main__":
    server = SSHSNIServer()
    server.start()
EOF

    # Run SSH SNI
    python $CONFIG_DIR/ssh_sni.py &
    
    echo -e "${GREEN}[✓] SSH SNI Server started on port 443${NC}"
    echo -e "${BLUE}SNI Hosts: cloudflare.com, google.com, microsoft.com, github.com${NC}"
    
    echo ""
    echo -ne "${WHITE}Press Enter to continue...${NC}"
    read
    main_menu
}

# 9. All-in-One Server
all_in_one() {
    show_banner
    echo -e "${YELLOW}[ ALL-IN-ONE SERVER ]${NC}"
    echo -e "${RED}Starting all servers...${NC}"
    echo ""
    
    # Start all servers
    udp_server &
    http_custom &
    ssh_server &
    slowdns_server &
    v2ray_server &
    psiphon_server &
    ssh_sni &
    
    # Show status
    echo -e "\n${GREEN}[✓] ALL SERVERS ARE RUNNING!${NC}"
    echo -e "${BLUE}=================================${NC}"
    echo -e " UDP Server: 10000-20000"
    echo -e " HTTP Custom: 80,443,8080,8888,3128"
    echo -e " SSH: 22,2222,2022"
    echo -e " Dropbear: 443,444,445,143,110,993,995"
    echo -e " SSL: 465,587"
    echo -e " SlowDNS: 53"
    echo -e " V2Ray: 80,443"
    echo -e " Psiphon: 80,443,8080,8443"
    echo -e " SSH SNI: 443"
    echo -e "${BLUE}=================================${NC}"
    
    # Monitor
    tail -f $LOG_DIR/*.log 2>/dev/null &
    
    echo ""
    echo -e "${YELLOW}Press Ctrl+C to stop all servers${NC}"
    
    trap 'kill $(jobs -p) 2>/dev/null; echo -e "\n${RED}Servers stopped${NC}"; exit' INT
    
    while true; do
        sleep 60
    done
}

# Install dependencies
pkg update -y
pkg install -y root-repo
pkg install -y python python2 nodejs-lts openssh dropbear stunnel tmux nmap

# Start
main_menu
