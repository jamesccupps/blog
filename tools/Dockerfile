# The same gem set GitHub Pages builds with (the `github-pages` gem pins Jekyll and every plugin it allows),
# so a local build looks like the live one. Used by tools/preview.ps1.
FROM ruby:3.3-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends build-essential git \
 && rm -rf /var/lib/apt/lists/*
RUN gem install github-pages --no-document
WORKDIR /src
