FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
# sürüm numarası build sırasında verilir: docker build --build-arg SURUM=1.0 ...
ARG SURUM=dev
ENV SURUM=$SURUM
USER 1001
CMD ["python", "app.py"]
