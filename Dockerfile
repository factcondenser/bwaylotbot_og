# syntax = docker/dockerfile:1

# Make sure RUBY_VERSION matches the Ruby version in .ruby-version and Gemfile
ARG RUBY_VERSION=3.3.6
FROM registry.docker.com/library/ruby:$RUBY_VERSION-slim AS base

# Make sure PYTHON_VERSION matches the Python version in .python-version
ARG PYTHON_VERSION=3.12.8
ARG PYTHON=Python-$PYTHON_VERSION

# Install curl, gcc (among other build essentials), and pip
RUN apt-get -y update; apt-get -y install curl build-essential python3-pip

# Build and install Python
RUN curl -O https://www.python.org/ftp/python/$PYTHON_VERSION/$PYTHON.tgz
RUN tar -xvzf $PYTHON.tgz

WORKDIR $PYTHON

RUN ./configure \
    --prefix=/opt/python/$PYTHON_VERSION \
    --enable-shared \
    LDFLAGS=-Wl,-rpath=/opt/python/$PYTHON_VERSION/lib
RUN make
RUN make install

# Rails app lives here
WORKDIR /rails

# Install Python dependencies
COPY requirements.txt ./
RUN pip install --break-system-packages -r requirements.txt

# Symlink undetected-chromedriver
RUN ln -s /usr/local/lib/python3.11/dist-packages/undetected-chromedriver undetected-chromedriver

# Set production environment
ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development"

# Throw-away build stage to reduce size of final image
FROM base AS build

# Install packages needed to build gems
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential git libpq-dev libvips pkg-config

# Install application gems
COPY Gemfile Gemfile.lock ./
RUN bundle install && \
    rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git && \
    bundle exec bootsnap precompile --gemfile

# Copy application code
COPY . .

# Precompile bootsnap code for faster boot times
RUN bundle exec bootsnap precompile app/ lib/

# Precompiling assets for production without requiring secret RAILS_MASTER_KEY
RUN ROLLBAR_ACCESS_TOKEN=dummy SECRET_KEY_BASE_DUMMY=1 ./bin/rails assets:precompile


# Final stage for app image
FROM base

# Install packages needed for deployment
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y curl libvips postgresql-client && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Copy built artifacts: gems, application
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY --from=build /rails /rails

# Run and own only the runtime files as a non-root user for security
RUN useradd rails --create-home --shell /bin/bash && \
    chown -R rails:rails db log storage tmp
USER rails:rails

# Entrypoint prepares the database.
ENTRYPOINT ["/rails/bin/docker-entrypoint"]

# Start the server by default, this can be overwritten at runtime
EXPOSE 3000
CMD ["./bin/rails", "server"]

# docker --debug build -t bwaylotbot -f Dockerfile .
# docker run -it -e POSTMARK_SERVER_API_TOKEN=683dc456-cb23-479c-b5bd-0884198f102a -e ROLLBAR_ACCESS_TOKEN=acfe125ad90146d9ae44ca39c38cc521 bwaylotbot


# data_path = os.path.abspath(os.path.expanduser(d))
# p = pathlib.Path(self.data_path)
# files = list(p.rglob("*chromedriver*"))
# most_recent = max(files, key=lambda f: f.stat().st_mtime)
