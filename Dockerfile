FROM python:3.10-slim
WORKDIR /app
RUN pip install --no-cache-dir pytest
COPY . .
ENV DATA_DIR=/data PORT=5000 PYTHONUNBUFFERED=1
EXPOSE 5000
CMD ["python", "-m", "app.server"]
