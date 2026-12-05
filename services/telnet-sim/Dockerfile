FROM python:3.12-alpine

COPY server.py /app/server.py

EXPOSE 23
USER 65534:65534
CMD ["python", "-u", "/app/server.py"]
