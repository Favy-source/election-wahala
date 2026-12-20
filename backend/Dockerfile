FROM python:3.12-slim

WORKDIR /app
COPY server.py /app/server.py

ENV EW_HOST=0.0.0.0
ENV PORT=8780
ENV EW_DB_PATH=/data/election_wahala_cloud.db

RUN mkdir -p /data
EXPOSE 8780

CMD ["python3", "/app/server.py"]
