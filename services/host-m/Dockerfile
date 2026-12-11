FROM python:3.12-alpine

RUN pip install --no-cache-dir scapy==2.6.1 \
    && apk add --no-cache iproute2 net-tools

COPY arp_poison.py /app/arp_poison.py

RUN chmod 755 /app/arp_poison.py

CMD ["sleep", "infinity"]
