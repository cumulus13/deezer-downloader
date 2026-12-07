FROM python:3.12-slim

COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    VIRTUAL_ENV=/opt/venv \
    PATH="/opt/venv/bin:$PATH"

RUN mkdir -p /var/lib/apt/lists/partial
RUN apt-get update
RUN apt-get install -y --no-install-recommends
RUN apt-get install -y git
RUN apt-get install -y wget
RUN apt-get install -y curl
RUN apt-get install -y nano
RUN apt-get install -y net-tools
RUN apt-get install -y iputils-ping
RUN apt-get install -y iproute2
RUN apt-get install -y fish
RUN apt-get install -y procps
RUN rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY . .

RUN uv venv /opt/venv
RUN uv pip install --python /opt/venv/bin/python poetry-core -r requirements.txt
RUN uv pip install --python /opt/venv/bin/python --no-build-isolation --no-deps -e .

RUN if [ -f deezer-downloader.ini ]; then \
        sed -i 's,port = 500*,port = 5000,' deezer-downloader.ini; \
        sed -i "s,.*command = /usr/bin/yt-dlp.*,command = $(which yt-dlp)," deezer-downloader.ini; \
    fi

ENV LOG_FILE=/log/deezer-downloader.log
ENV DEEZER_HOST=http://127.0.0.1:5000

RUN ln -sf /app/deezer_downloader/cli/cli.py /usr/local/bin/deez \
    && chmod +x /usr/local/bin/deez

EXPOSE 5000

CMD ["deezer-downloader", "-c", "deezer-downloader.ini"]

RUN uv pip install --python /opt/venv/bin/python waitress