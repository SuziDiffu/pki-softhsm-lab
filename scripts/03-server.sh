#!/usr/bin/env bash
# Act 3: issue the server certificate and serve it with nginx.
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); source "$HERE/env.sh"
openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -propquery "provider=default" -out server/server.key
openssl req -new -key server/server.key -subj "/O=PKI Lab/CN=server.pki.local" -out server/server.csr
openssl ca -name issuing_ca -extensions v3_server -notext -batch -in server/server.csr -out server/server.pem
cat server/server.pem issuing/issuing.pem > server/fullchain.pem
openssl verify -CAfile root/root.pem -untrusted issuing/issuing.pem server/server.pem
cat > nginx.conf <<EOF
worker_processes 1;
pid $LAB/nginx.pid;
error_log $LAB/nginx-error.log;
events { worker_connections 64; }
http {
  access_log off;
  default_type text/plain;
  server {
    listen 8443 ssl;
    server_name server.pki.local;
    ssl_certificate $LAB/server/fullchain.pem;
    ssl_certificate_key $LAB/server/server.key;
    ssl_protocols TLSv1.2 TLSv1.3;
    location / { return 200 "Hello from my own PKI.\n"; }
  }
}
EOF
sudo nginx -c "$LAB/nginx.conf"
sleep 1
curl --cacert root/root.pem --resolve server.pki.local:8443:127.0.0.1 https://server.pki.local:8443
sudo nginx -c "$LAB/nginx.conf" -s stop
