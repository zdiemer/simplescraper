FROM python:3.15-slim-trixie

# The installer requires curl (and certificates) to download the release archive.
# libatomic1 is needed by the Node binary bundled with Playwright >= 1.66, which
# has to run before `playwright install --with-deps` can install anything.
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates libatomic1

# Download the latest installer
ADD https://astral.sh/uv/install.sh /uv-installer.sh

# Run the installer then remove it
RUN sh /uv-installer.sh && rm /uv-installer.sh

# Ensure the installed binary is on the `PATH`
ENV PATH="/root/.local/bin/:$PATH"

COPY . .

# Set up uv environment
RUN uv sync
ENV PATH="/.venv/bin:$PATH"

# Install Playwright and XVFB for browser based scraping
RUN playwright install --with-deps && \
    apt-get install -y xvfb