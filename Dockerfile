FROM python:3.13-slim AS base

ENV POETRY_HOME=/opt/poetry
ENV PATH=${POETRY_HOME}/bin:${PATH}

RUN apt-get update \
    && apt-get install --no-install-recommends -y \
    curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN curl -sSL https://install.python-poetry.org | python3 - && poetry --version

FROM base AS builder

WORKDIR /scraper
COPY . .
RUN poetry config virtualenvs.in-project true
RUN poetry install --no-interaction

FROM base AS runner

# Install dependencies and Chromium + Chromedriver
RUN apt-get update && apt-get install -y --no-install-recommends \
    chromium \
    chromium-driver \
    fonts-liberation \
    libnss3 \
    libxss1 \
    libasound2 \
    libatk1.0-0 \
    libatk-bridge2.0-0 \
    libcups2 \
    libdbus-1-3 \
    libdrm2 \
    libxcomposite1 \
    libxdamage1 \
    libxrandr2 \
    xdg-utils \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Set environment variables for Chrome and ChromeDriver binaries
ENV CHROME_BIN=/usr/bin/chromium
ENV CHROMEDRIVER_PATH=/usr/bin/chromedriver
ENV PATH=$PATH:/usr/bin

WORKDIR /scraper
COPY --from=builder /scraper /scraper

# Set user and group
ARG user=scraper
ARG group=scraper
ARG uid=1000
ARG gid=1000
RUN groupadd -g ${gid} ${group}
RUN useradd -u ${uid} -g ${group} -s /bin/sh -m ${user}

#  ownership
RUN chown -R ${uid}:${gid} /scraper /usr/bin/chromium /usr/bin/chromedriver

#  excecutions
RUN chmod +x /scraper/entrypoint.sh /usr/bin/chromium /usr/bin/chromedriver

USER ${uid}:${gid}

ENV ENVIRONMENT="development"

WORKDIR /scraper
ENTRYPOINT [ "/scraper/entrypoint.sh" ]
