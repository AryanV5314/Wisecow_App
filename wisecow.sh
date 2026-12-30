
#!/usr/bin/env bash

SRVPORT=4499

prerequisites() {
    command -v cowsay >/dev/null 2>&1 &&
    command -v fortune >/dev/null 2>&1 ||
        {
            echo "Install prerequisites."
            exit 1
        }
}

main() {
    prerequisites
    echo "Wisdom served on port=$SRVPORT..."

    while [ 1 ]; do
        mod=`fortune`

        {
            printf 'HTTP/1.1 200 OK\r\n'
            printf 'Content-Type: text/html\r\n'
            printf 'Connection: close\r\n'
            printf '\r\n'
            printf '<pre>%s</pre>\n' "`cowsay "$mod"`"
        } | nc -lN $SRVPORT

        sleep 0.01
    done
}

main
