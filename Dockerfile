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
# Install Firefox and dependencies
RUN apt-get update && apt-get install -y \
    firefox-esr \
    wget \
    tar \
    libdbus-glib-1-2 \
    libgtk-3-0 \
    libxt6 \
    libx11-xcb1 \
    libdrm2 \
    libxcomposite1 \
    libxdamage1 \
    libxrandr2 \
    libgbm1 \
    libasound2 \
    libnss3 \
    libatk1.0-0 \
    libatk-bridge2.0-0 \
    libpangocairo-1.0-0 \
    libxss1 \
    libwayland-client0 \
    libwayland-cursor0 \
    libwayland-egl1 \
    libwayland-server0 \
    libcurl3-gnutls \
    --no-install-recommends && \
    rm -rf /var/lib/apt/lists/*

# Download and install Geckodriver
ARG GECKODRIVER_VERSION=0.32.0
RUN wget https://github.com/mozilla/geckodriver/releases/download/v${GECKODRIVER_VERSION}/geckodriver-v${GECKODRIVER_VERSION}-linux64.tar.gz && \
    tar -xvzf geckodriver-v${GECKODRIVER_VERSION}-linux64.tar.gz && \
    mv geckodriver /usr/local/bin/ && \
    rm geckodriver-v${GECKODRIVER_VERSION}-linux64.tar.gz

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
RUN chown -R ${uid}:${gid} /scraper /usr/local/bin/geckodriver /usr/bin/firefox-esr

#  excecutions
RUN chmod +x /scraper/entrypoint.sh /usr/bin/firefox-esr /usr/bin/firefox-esr

USER ${uid}:${gid}

ENV ENVIRONMENT="development"

WORKDIR /scraper
ENTRYPOINT [ "/scraper/entrypoint.sh" ]
